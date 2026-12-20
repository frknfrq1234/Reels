import { copyFileSync, mkdirSync, readFileSync, writeFileSync } from 'node:fs';
import { defineConfig } from 'vite';
import react from '@vitejs/plugin-react';

export default defineConfig({
  base: './',
  plugins: [react(), {
    name: 'static-host-spa-fallback',
    closeBundle() {
      const html = readFileSync('dist/index.html', 'utf8');
      copyFileSync('dist/index.html', 'dist/404.html');
      mkdirSync('dist/admin', { recursive: true });
      const adminHtml = html
        .replaceAll('./assets/', '../assets/')
        .replace('</head>', '<meta name="robots" content="noindex, nofollow" /></head>');
      writeFileSync('dist/admin/index.html', adminHtml);
    },
  }],
  server: { host: '0.0.0.0', allowedHosts: true },
});
