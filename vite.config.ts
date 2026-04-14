import { defineConfig } from 'vite';
import react from '@vitejs/plugin-react-swc';
import { viteStaticCopy } from 'vite-plugin-static-copy';

// https://vitejs.dev/config/
export default defineConfig({
  plugins: [
    react(),
    viteStaticCopy({
      targets: [
        {
          src: 'public/manifest',
          dest: ''
        }
      ]
    })
  ],
  server: {
    port: 3000,
    open: false
  },
  build: {
    outDir: 'build',
    emptyOutDir: true,
    sourcemap: true
  }
});
