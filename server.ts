import express from 'express';
import path from 'node:path';
import fs from 'node:fs';
import { fileURLToPath } from 'node:url';

const __filename = fileURLToPath(import.meta.url);
const __dirname = path.dirname(__filename);

const PORT = Number(process.env.PORT || 3000);
const isProd = process.env.NODE_ENV === 'production';

async function startServer() {
  const app = express();

  // Serve real Godot .glb character, animal, and Old Delhi stage models cleanly
  const godotAssetsDir = path.resolve(__dirname, 'chotu-mobile/assets');
  if (fs.existsSync(godotAssetsDir)) {
    app.use(
      '/game-assets',
      express.static(godotAssetsDir, {
        maxAge: isProd ? '1d' : 0,
        setHeaders(res, filePath) {
          if (filePath.endsWith('.glb')) {
            res.setHeader('Content-Type', 'model/gltf-binary');
          }
        },
      })
    );
  }

  app.get('/api/health', (_req, res) => {
    res.json({ ok: true, godotAssetsAvailable: fs.existsSync(godotAssetsDir) });
  });

  if (!isProd) {
    const { createServer: createViteServer } = await import('vite');
    const vite = await createViteServer({
      server: {
        middlewareMode: true,
        hmr: process.env.DISABLE_HMR !== 'true',
      },
      appType: 'spa',
    });
    app.use(vite.middlewares);
  } else {
    const distDir = path.resolve(__dirname, 'dist');
    app.use(express.static(distDir));
    app.get('*', (_req, res) => {
      res.sendFile(path.join(distDir, 'index.html'));
    });
  }

  app.listen(PORT, '0.0.0.0', () => {
    console.log(`Chotu Monsoon dev server running at http://0.0.0.0:${PORT}`);
  });
}

startServer().catch((err) => {
  console.error('Failed to start server:', err);
  process.exit(1);
});
