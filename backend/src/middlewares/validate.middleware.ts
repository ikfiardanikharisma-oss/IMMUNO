import { NextFunction, Request, Response } from 'express';
import { z } from 'zod';
import { BadRequestError, FieldError } from '../lib/errors';

interface ValidationSchemas {
  body?: z.ZodTypeAny;
  query?: z.ZodTypeAny;
  params?: z.ZodTypeAny;
}

export function validate(schemas: ValidationSchemas) {
  return (req: Request, _res: Response, next: NextFunction): void => {
    const allErrors: FieldError[] = [];

    if (schemas.body) {
      const result = schemas.body.safeParse(req.body);
      if (!result.success) {
        for (const issue of result.error.issues) {
          allErrors.push({
            field: issue.path.join('.') || 'body',
            message: issue.message,
          });
        }
      } else {
        req.body = result.data;
      }
    }

    if (schemas.query) {
      const result = schemas.query.safeParse(req.query);
      if (!result.success) {
        for (const issue of result.error.issues) {
          allErrors.push({
            field: issue.path.join('.') || 'query',
            message: issue.message,
          });
        }
      } else {
        Object.assign(req.query, result.data);
      }
    }

    if (schemas.params) {
      const result = schemas.params.safeParse(req.params);
      if (!result.success) {
        for (const issue of result.error.issues) {
          allErrors.push({
            field: issue.path.join('.') || 'params',
            message: issue.message,
          });
        }
      } else {
        Object.assign(req.params, result.data);
      }
    }

    if (allErrors.length > 0) {
      next(new BadRequestError('Data yang dikirim belum valid.', allErrors));
      return;
    }

    next();
  };
}
