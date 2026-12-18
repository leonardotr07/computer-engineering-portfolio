import tailwindcss from '@tailwindcss/vite'
import react from '@vitejs/plugin-react'
import { defineConfig } from 'vite'

// https://vite.dev/config/
export default defineConfig({
  plugins: [react(), tailwindcss()],
  server: {
    port: 5173,
    // En desarrollo el frontend llama a /api y Vite lo reenvía al backend
    // Spring Boot: mismo origen, sin CORS. En produccion (Vercel) se usa
    // VITE_API_BASE_URL y el CORS permitido por el backend.
    proxy: {
      '/api': {
        target: 'http://localhost:8080',
        changeOrigin: true,
      },
    },
  },
})
