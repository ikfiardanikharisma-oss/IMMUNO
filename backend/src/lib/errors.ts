export interface FieldError {
  field: string;
  message: string;
}

export class AppError extends Error {
  public readonly statusCode: number;
  public readonly errors: FieldError[];

  constructor(
    statusCode: number,
    message: string,
    errors: FieldError[] = [],
  ) {
    super(message);
    this.name = this.constructor.name;
    this.statusCode = statusCode;
    this.errors = errors;
  }
}

export class BadRequestError extends AppError {
  constructor(message = 'Permintaan tidak valid.', errors: FieldError[] = []) {
    super(400, message, errors);
  }
}

export class UnauthorizedError extends AppError {
  constructor(message = 'Sesi tidak valid atau belum masuk.') {
    super(401, message);
  }
}

export class ForbiddenError extends AppError {
  constructor(message = 'Kamu tidak memiliki akses ke fitur ini.') {
    super(403, message);
  }
}

export class NotFoundError extends AppError {
  constructor(message = 'Data tidak ditemukan.') {
    super(404, message);
  }
}

export class ConflictError extends AppError {
  constructor(message = 'Data sudah terdaftar.', errors: FieldError[] = []) {
    super(409, message, errors);
  }
}
