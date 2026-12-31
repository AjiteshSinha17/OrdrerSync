import app from './app';
import { logger } from './utils/app_logger';

const port = process.env.PORT || 3000;
const env = process.env.NODE_ENV || 'development';

const server = app.listen(Number(port), '0.0.0.0', () => {
  logger.info(`⚡ OrderSync Mock Server running in [${env}] mode on port ${port} (0.0.0.0)`);
});

let shuttingDown = false;

function shutdown(signal: NodeJS.Signals): void {
  if (shuttingDown) return;
  shuttingDown = true;

  logger.info({ signal }, 'Stopping HTTP server');
  const timeout = setTimeout(() => {
    logger.error('HTTP shutdown deadline exceeded');
    process.exit(1);
  }, 10_000);
  timeout.unref();

  // Stop accepting connections and allow active requests to finish.
  server.close((error) => {
    clearTimeout(timeout);
    if (error) {
      logger.error({ err: error }, 'HTTP shutdown failed');
      process.exitCode = 1;
      return;
    }
    logger.info('HTTP server stopped');
  });
  server.closeIdleConnections();
}

process.on('SIGTERM', shutdown);
process.on('SIGINT', shutdown);
