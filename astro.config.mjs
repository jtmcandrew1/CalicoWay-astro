import { defineConfig } from 'astro/config';
import sitemap from '@astrojs/sitemap';

export default defineConfig({
  site: 'https://www.calicoway.com',
  trailingSlash: 'never',
  // Styles are embedded in each page, so a deploy never has a page pointing at a missing CSS file.
  build: { format: 'file', inlineStylesheets: 'always' },
  integrations: [sitemap()],
});
