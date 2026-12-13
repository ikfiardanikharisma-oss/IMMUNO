import nodemailer from 'nodemailer';
import { env } from './env';

function isSmtpConfigured(): boolean {
  return Boolean(env.SMTP_HOST && env.SMTP_USER && env.SMTP_PASS);
}

export async function sendPasswordResetEmail(
  toEmail: string,
  resetToken: string,
): Promise<void> {
  const resetUrl = `immuno://reset-password?token=${encodeURIComponent(resetToken)}`;

  if (!isSmtpConfigured()) {
    if (env.NODE_ENV === 'development') {
      console.info(
        `[DEV MAIL] Tautan reset sandi untuk ${toEmail}: ${resetUrl}`,
      );
    }
    return;
  }

  const transporter = nodemailer.createTransport({
    host: env.SMTP_HOST,
    port: env.SMTP_PORT,
    secure: env.SMTP_PORT === 465,
    auth: {
      user: env.SMTP_USER,
      pass: env.SMTP_PASS,
    },
  });

  await transporter.sendMail({
    from: env.SMTP_FROM,
    to: toEmail,
    subject: 'Atur ulang kata sandi Immuno',
    text: [
      'Halo,',
      '',
      'Kami menerima permintaan untuk mengatur ulang kata sandi akun Immuno kamu.',
      `Tautan reset (berlaku 1 jam): ${resetUrl}`,
      '',
      'Jika kamu tidak merasa meminta ini, abaikan saja email ini.',
    ].join('\n'),
  });
}
