import { fileURLToPath } from 'node:url';
import { defineConfig } from 'vite';

export default defineConfig({
  build: {
    outDir: fileURLToPath(new URL('./app/static/generated', import.meta.url)),
    emptyOutDir: true,
    cssCodeSplit: false,
    rollupOptions: {
      input: fileURLToPath(new URL('./frontend/main.jsx', import.meta.url)),
      output: {
        entryFileNames: 'mantine.js',
        assetFileNames: 'mantine.css',
      },
    },
  },
});