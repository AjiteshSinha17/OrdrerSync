import express from 'express';
import cors from 'cors';
import helmet from 'helmet';
import dotenv from 'dotenv';
import apiRouter from './routes';
import { errorHandler } from './middlewares/error_handler';
import { logger } from './utils/app_logger';

dotenv.config();

const app = express();
const apiPrefix = process.env.API_PREFIX || '/api/v1';

// Security Middlewares
app.use(helmet());
app.use(cors());
app.use(express.json());

// Request logging middleware
app.use((req, res, next) => {
  const startTime = Date.now();
  res.on('finish', () => {
    const duration = Date.now() - startTime;
    logger.info({
      method: req.method,
      path: req.originalUrl,
      status: res.statusCode,
      duration: `${duration}ms`,
    });
  });
  next();
});

// Lightweight liveness probe (does not check database readiness).
app.get('/health', (_req, res) => {
  res.status(200).json({ status: 'ok' });
});

// Map API Routes
app.use(apiPrefix, apiRouter);

// Fallback for 404
app.use((req, res) => {
  res.status(404).json({
    success: false,
    message: `Cannot ${req.method} ${req.originalUrl}`,
    timestamp: new Date().toISOString(),
  });
});

// Centralized Error Handling
app.use(errorHandler);

export default app;
