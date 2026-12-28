import { defineConfig } from 'vite';
import react from '@vitejs/plugin-react';

// Relative asset paths work both locally and under a GitHub Pages repository path.
export default defineConfig({
  plugins: [react()],
  base: './',
  build: { rolldownOptions: { input: ['index.html', 'recherche.html'] } },
});
