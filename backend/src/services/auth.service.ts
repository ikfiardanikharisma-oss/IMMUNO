import crypto from 'crypto';
import bcrypt from 'bcryptjs';
import { ConditionType } from '@prisma/client';
import { APP_CONFIG } from '../lib/config';
import {
  BadRequestError,
  ConflictError,
  NotFoundError,
  UnauthorizedError,
} from '../lib/errors';
import { sendPasswordResetEmail } from '../lib/mailer';
import { prisma } from '../lib/prisma';
import { signAuthToken } from '../middlewares/auth.middleware';

export interface PublicOwnAccount {
  id: string;
  username: string;
  email: string;
  bio: string;
  city: string;
  ageRange: string | null;
  avatarUrl: string | null;
  conditions: ConditionType[];
  showCondition: boolean;
  showCity: boolean;
  isPrivate: boolean;
}

function mapConditionInput(value: string): ConditionType {
  const normalized = value.trim().toUpperCase();
  if (normalized in ConditionType) {
    return ConditionType[normalized as keyof typeof ConditionType];
  }
  throw new BadRequestError(`Kondisi tidak dikenal: ${value}`);
}

function formatOwnAccount(user: {
  id: string;
  email: string;
  profile: {
    username: string;
    bio: string;
    city: string;
    ageRange: string | null;
    avatarUrl: string | null;
    showCondition: boolean;
    showCity: boolean;
    isPrivate: boolean;
  } | null;
  conditions: { condition: ConditionType }[];
}): PublicOwnAccount {
  if (!user.profile) {
    throw new NotFoundError('Profil akun tidak ditemukan.');
  }
  return {
    id: user.id,
    username: user.profile.username,
    email: user.email,
    bio: user.profile.bio,
    city: user.profile.city,
    ageRange: user.profile.ageRange,
    avatarUrl: user.profile.avatarUrl,
    conditions: user.conditions.map((c) => c.condition),
    showCondition: user.profile.showCondition,
    showCity: user.profile.showCity,
    isPrivate: user.profile.isPrivate,
  };
}

export async function registerUser(input: {
  username: string;
  email: string;
  password: string;
  conditions?: string[];
  city?: string;
}) {
  const username = input.username.trim().toLowerCase();
  const email = input.email.trim().toLowerCase();
  const city = input.city?.trim() ?? '';
  const conditionEnums = Array.from(
    new Set((input.conditions ?? []).map(mapConditionInput)),
  );

  const [existingEmail, existingUsername] = await Promise.all([
    prisma.user.findUnique({ where: { email }, select: { id: true } }),
    prisma.profile.findUnique({ where: { username }, select: { id: true } }),
  ]);

  if (existingEmail) {
    throw new ConflictError('Email sudah terdaftar.', [
      { field: 'email', message: 'Email sudah terdaftar.' },
    ]);
  }
  if (existingUsername) {
    throw new ConflictError('Username samaran sudah dipakai.', [
      { field: 'username', message: 'Username samaran sudah dipakai.' },
    ]);
  }

  const passwordHash = await bcrypt.hash(
    input.password,
    APP_CONFIG.BCRYPT_ROUNDS,
  );

  const created = await prisma.$transaction(async (tx) => {
    const user = await tx.user.create({
      data: {
        email,
        passwordHash,
        lastLoginAt: new Date(),
        profile: {
          create: {
            username,
            city,
          },
        },
        settings: {
          create: {},
        },
        conditions: conditionEnums.length
          ? {
              create: conditionEnums.map((condition) => ({ condition })),
            }
          : undefined,
      },
      include: {
        profile: true,
        conditions: true,
      },
    });
    return user;
  });

  const account = formatOwnAccount(created);
  const token = signAuthToken({ sub: account.id, username: account.username });
  return { token, user: account };
}

export async function loginUser(input: {
  identifier: string;
  password: string;
}) {
  const normalized = input.identifier.trim().toLowerCase().replace(/^@/, '');
  const genericError = new UnauthorizedError(
    'Email/username atau kata sandi salah.',
  );

  const user = await prisma.user.findFirst({
    where: {
      OR: [
        { email: normalized },
        { profile: { is: { username: normalized } } },
      ],
    },
    include: {
      profile: true,
      conditions: true,
    },
  });

  if (!user || !user.profile) {
    throw genericError;
  }

  const isValid = await bcrypt.compare(input.password, user.passwordHash);
  if (!isValid) {
    throw genericError;
  }

  await prisma.user.update({
    where: { id: user.id },
    data: { lastLoginAt: new Date() },
  });

  const account = formatOwnAccount(user);
  const token = signAuthToken({ sub: account.id, username: account.username });
  return { token, user: account };
}

export async function getOwnProfile(userId: string): Promise<PublicOwnAccount> {
  const user = await prisma.user.findUnique({
    where: { id: userId },
    include: {
      profile: true,
      conditions: true,
    },
  });
  if (!user) {
    throw new NotFoundError('Akun tidak ditemukan.');
  }
  return formatOwnAccount(user);
}

export async function updateOwnProfile(
  userId: string,
  input: {
    city?: string;
    conditions?: ConditionType[];
  },
): Promise<PublicOwnAccount> {
  const uniqueConditions =
    input.conditions !== undefined
      ? Array.from(new Set(input.conditions))
      : undefined;

  await prisma.$transaction(async (tx) => {
    if (input.city !== undefined) {
      await tx.profile.update({
        where: { userId },
        data: { city: input.city },
      });
    }
    if (uniqueConditions !== undefined) {
      await tx.profileCondition.deleteMany({
        where: { userId },
      });
      if (uniqueConditions.length > 0) {
        await tx.profileCondition.createMany({
          data: uniqueConditions.map((condition) => ({ userId, condition })),
        });
      }
    }
  });

  return getOwnProfile(userId);
}

export async function requestPasswordReset(emailInput: string): Promise<void> {
  const email = emailInput.trim().toLowerCase();
  const user = await prisma.user.findUnique({
    where: { email },
    select: { id: true, email: true },
  });

  if (!user) {
    return;
  }

  const rawToken = crypto.randomBytes(32).toString('hex');
  const tokenHash = crypto
    .createHash('sha256')
    .update(rawToken)
    .digest('hex');
  const expiresAt = new Date(Date.now() + APP_CONFIG.RESET_TOKEN_TTL_MS);

  await prisma.passwordResetToken.create({
    data: {
      userId: user.id,
      tokenHash,
      expiresAt,
    },
  });

  await sendPasswordResetEmail(user.email, rawToken);
}

export async function resetPasswordWithToken(input: {
  token: string;
  password: string;
}): Promise<void> {
  const tokenHash = crypto
    .createHash('sha256')
    .update(input.token.trim())
    .digest('hex');

  const record = await prisma.passwordResetToken.findUnique({
    where: { tokenHash },
  });

  if (!record || record.usedAt !== null || record.expiresAt <= new Date()) {
    throw new BadRequestError(
      'Tautan reset kata sandi tidak valid atau sudah kedaluwarsa.',
    );
  }

  const passwordHash = await bcrypt.hash(
    input.password,
    APP_CONFIG.BCRYPT_ROUNDS,
  );

  await prisma.$transaction([
    prisma.user.update({
      where: { id: record.userId },
      data: { passwordHash },
    }),
    prisma.passwordResetToken.update({
      where: { id: record.id },
      data: { usedAt: new Date() },
    }),
  ]);
}

export async function changeOwnPassword(input: {
  userId: string;
  currentPassword: string;
  newPassword: string;
}): Promise<void> {
  const user = await prisma.user.findUnique({
    where: { id: input.userId },
    select: { id: true, passwordHash: true },
  });
  if (!user) {
    throw new NotFoundError('Akun tidak ditemukan.');
  }

  const matches = await bcrypt.compare(
    input.currentPassword,
    user.passwordHash,
  );
  if (!matches) {
    throw new BadRequestError('Kata sandi saat ini tidak sesuai.', [
      { field: 'currentPassword', message: 'Kata sandi saat ini tidak sesuai.' },
    ]);
  }

  const passwordHash = await bcrypt.hash(
    input.newPassword,
    APP_CONFIG.BCRYPT_ROUNDS,
  );
  await prisma.user.update({
    where: { id: user.id },
    data: { passwordHash },
  });
}
