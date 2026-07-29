import app from './app';
import { logger } from './utils/app_logger';

const port = process.env.PORT || 3000;
const env = process.env.NODE_ENV || 'development';

app.listen(Number(port), '0.0.0.0', () => {
  logger.info(`⚡ OrderSync Mock Server running in [${env}] mode on port ${port} (0.0.0.0)`);
});
