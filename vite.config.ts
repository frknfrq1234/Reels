import { copyFileSync } from 'node:fs';
import { defineConfig } from 'vite';
import react from '@vitejs/plugin-react';

export default defineConfig({
  base: './',
  plugins: [react(), {
    name: 'static-host-spa-fallback',
    closeBundle() { copyFileSync('dist/index.html', 'dist/404.html'); },
  }],
  server: { host: '0.0.0.0', allowedHosts: true },
});
