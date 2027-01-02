import { defineConfig } from 'astro/config';

export default defineConfig({
  outDir: './dist',
  i18n: {
    defaultLocale: 'en',
    locales: ['en', 'zh'],
    routing: { prefixDefaultLocale: true, redirectToDefaultLocale: false },
  },
  vite: {
    preview: { strictPort: true },
  },
});
