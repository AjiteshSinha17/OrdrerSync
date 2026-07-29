import { Request, Response, NextFunction } from 'express';
import { logger } from '../utils/app_logger';

/// Centralized Error Handler Middleware.
export const errorHandler = (
  err: any,
  req: Request,
  res: Response,
  next: NextFunction
): void => {
  logger.error({
    msg: err.message || 'Server error',
    error: err,
    path: req.path,
    method: req.method,
  });

  const statusCode = err.status || 500;
  const message = err.message || 'Internal Server Error';

  res.status(statusCode).json({
    success: false,
    message,
    timestamp: new Date().toISOString(),
  });
};
