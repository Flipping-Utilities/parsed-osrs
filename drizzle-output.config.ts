import 'dotenv/config';

import { defineConfig } from 'drizzle-kit';

export default defineConfig({
  out: './drizzle-output',
  schema: './src/modules/database/output-schema.ts',
  dialect: 'sqlite',
  dbCredentials: {
    // Output of `npm run build:db` (never the scraper's data/database.sqlite).
    url: './dist/wiki.sqlite',
  },
});
