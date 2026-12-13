import http from "node:http";
import fs from "node:fs";
import path from "node:path";
import { fileURLToPath } from "node:url";

const ROOT = path.dirname(fileURLToPath(import.meta.url));
const PORT = Number(process.env.PORT || 3000);
const HOST = "0.0.0.0";

const MIME = {
  ".html": "text/html; charset=utf-8",
  ".js": "application/javascript; charset=utf-8",
  ".css": "text/css; charset=utf-8",
  ".png": "image/png",
  ".jpg": "image/jpeg",
  ".jpeg": "image/jpeg",
  ".webp": "image/webp",
  ".svg": "image/svg+xml",
  ".md": "text/plain; charset=utf-8",
  ".json": "application/json; charset=utf-8",
  ".txt": "text/plain; charset=utf-8",
  ".glb": "model/gltf-binary",
};

function countFiles(dir, predicate) {
  if (!fs.existsSync(dir)) return 0;
  let total = 0;
  for (const entry of fs.readdirSync(dir, { withFileTypes: true })) {
    if (entry.name.startsWith(".") || entry.name === "node_modules") continue;
    const full = path.join(dir, entry.name);
    if (entry.isDirectory()) {
      total += countFiles(full, predicate);
    } else if (predicate(entry.name)) {
      total += 1;
    }
  }
  return total;
}

function listFiles(dir, baseDir, predicate, out = []) {
  if (!fs.existsSync(dir)) return out;
  for (const entry of fs.readdirSync(dir, { withFileTypes: true })) {
    if (entry.name.startsWith(".")) continue;
    const full = path.join(dir, entry.name);
    if (entry.isDirectory()) {
      listFiles(full, baseDir, predicate, out);
    } else if (predicate(entry.name)) {
      out.push(path.relative(baseDir, full).replace(/\\/g, "/"));
    }
  }
  return out.sort();
}

function escapeHtml(str) {
  return String(str)
    .replace(/&/g, "&amp;")
    .replace(/</g, "&lt;")
    .replace(/>/g, "&gt;")
    .replace(/"/g, "&quot;");
}

function renderDashboard() {
  const godotDir = path.join(ROOT, "chotu-gully");
  const docsDir = path.join(ROOT, "docs");
  const conceptsDir = path.join(ROOT, "assets_concept");

  const gdCount = countFiles(godotDir, (n) => n.endsWith(".gd"));
  const shaderCount = countFiles(godotDir, (n) => n.endsWith(".gdshader"));
  const glbCount = countFiles(godotDir, (n) => n.endsWith(".glb"));
  const conceptImgs = listFiles(conceptsDir, ROOT, (n) => /\.(png|jpg|jpeg|webp)$/i.test(n));
  const docFiles = listFiles(docsDir, ROOT, (n) => n.endsWith(".md"));
  const hasGlbOpener = fs.existsSync(path.join(godotDir, "tools", "glb_opener.html"));
  const hasKeyArt = fs.existsSync(path.join(godotDir, "game", "assets", "ui", "home_chotu_still.jpg"));

  const title = "Chotu: Gully of Shadows — Godot 4.7 Workspace";
  const desc =
    "Godot 4.7+ 2.5D Old Delhi stealth-horror platformer (chotu-gully) with 3D parallax alleyways, GLB assets, shaders, and interactive GLB inspector.";

  const docItems = docFiles
    .map(
      (f) =>
        `<li><a href="/${encodeURI(f)}" target="_blank" rel="noopener">${escapeHtml(
          path.basename(f)
        )}</a></li>`
    )
    .join("");

  const galleryItems = conceptImgs
    .slice(0, 24)
    .map(
      (f) => `
      <figure class="card">
        <a href="/${encodeURI(f)}" target="_blank" rel="noopener">
          <img src="/${encodeURI(f)}" alt="${escapeHtml(path.basename(f))}" loading="lazy" />
        </a>
        <figcaption>${escapeHtml(f.replace(/^assets_concept\//, ""))}</figcaption>
      </figure>`
    )
    .join("");

  return `<!doctype html>
<html lang="en">
<head>
  <meta charset="utf-8" />
  <meta name="viewport" content="width=device-width, initial-scale=1" />
  <title>${escapeHtml(title)}</title>
  <meta name="description" content="${escapeHtml(desc)}" />
  <meta property="og:title" content="${escapeHtml(title)}" />
  <meta property="og:description" content="${escapeHtml(desc)}" />
  <style>
    :root { color-scheme: dark; }
    * { box-sizing: border-box; }
    body {
      margin: 0;
      font-family: system-ui, -apple-system, Segoe UI, Roboto, sans-serif;
      background: #0a0d14;
      color: #eae4d8;
      line-height: 1.5;
    }
    header {
      padding: 28px 32px 24px;
      border-bottom: 1px solid rgba(242, 184, 82, 0.22);
      background: linear-gradient(180deg, #111827 0%, #0a0d14 100%);
    }
    .header-inner {
      max-width: 1280px;
      margin: 0 auto;
      display: flex;
      flex-wrap: wrap;
      align-items: center;
      justify-content: space-between;
      gap: 20px;
    }
    .eyebrow {
      font-size: 11px;
      letter-spacing: 0.18em;
      text-transform: uppercase;
      color: #f2b852;
      margin: 0 0 6px;
    }
    h1 { margin: 0 0 8px; font-size: 26px; font-weight: 600; }
    p.sub { margin: 0; color: #9aa4b6; max-width: 68ch; font-size: 14px; }
    .actions { display: flex; gap: 10px; flex-wrap: wrap; margin-top: 14px; }
    .btn {
      display: inline-block;
      padding: 9px 16px;
      border-radius: 5px;
      font-size: 13px;
      font-weight: 600;
      text-decoration: none;
      background: rgba(242, 184, 82, 0.16);
      border: 1px solid rgba(242, 184, 82, 0.65);
      color: #f8d486;
    }
    .btn:hover { background: rgba(242, 184, 82, 0.28); color: #fff4d6; }
    .hero-thumb {
      width: 280px;
      aspect-ratio: 16 / 9;
      border-radius: 6px;
      object-fit: cover;
      border: 1px solid rgba(242, 184, 82, 0.28);
    }
    main { padding: 24px 32px 48px; max-width: 1280px; margin: 0 auto; }
    .stats {
      display: grid;
      grid-template-columns: repeat(auto-fit, minmax(170px, 1fr));
      gap: 12px;
      margin-bottom: 28px;
    }
    .stat {
      background: #101622;
      border: 1px solid rgba(242, 184, 82, 0.2);
      border-radius: 6px;
      padding: 14px 16px;
    }
    .stat strong { display: block; font-size: 24px; color: #f6c970; }
    .stat span { font-size: 12px; color: #9aa4b6; }
    h2 {
      font-size: 13px;
      letter-spacing: 0.14em;
      text-transform: uppercase;
      color: #f2b852;
      margin: 28px 0 12px;
    }
    ul.docs {
      list-style: none;
      padding: 0;
      margin: 0;
      display: grid;
      grid-template-columns: repeat(auto-fit, minmax(260px, 1fr));
      gap: 8px;
    }
    ul.docs a {
      display: block;
      padding: 10px 14px;
      background: #101622;
      border: 1px solid rgba(255, 255, 255, 0.08);
      border-radius: 5px;
      color: #eae4d8;
      text-decoration: none;
      font-size: 13px;
    }
    ul.docs a:hover { border-color: rgba(242, 184, 82, 0.6); color: #f6c970; }
    .grid {
      display: grid;
      grid-template-columns: repeat(auto-fill, minmax(180px, 1fr));
      gap: 12px;
    }
    .card {
      margin: 0;
      background: #101622;
      border: 1px solid rgba(255, 255, 255, 0.08);
      border-radius: 6px;
      overflow: hidden;
    }
    .card img {
      width: 100%;
      aspect-ratio: 1 / 1;
      object-fit: cover;
      display: block;
      background: #06090f;
    }
    .card figcaption {
      padding: 8px 10px;
      font-size: 11px;
      color: #9aa4b6;
      word-break: break-word;
    }
  </style>
</head>
<body>
  <header>
    <div class="header-inner">
      <div>
        <p class="eyebrow">Godot 4.7+ Native Project Workspace</p>
        <h1>Chotu: Gully of Shadows</h1>
        <p class="sub">Open <code>chotu-gully/project.godot</code> in Godot 4.7+ to playtest the 2.5D Old Delhi stealth-horror game. Inspect all ${glbCount} 3D GLB assets or browse docs below.</p>
        ${hasGlbOpener ? `<div class="actions"><a class="btn" href="/chotu-gully/tools/glb_opener.html">Open 3D GLB Asset Inspector (${glbCount} models)</a></div>` : ""}
      </div>
      ${hasKeyArt ? `<img class="hero-thumb" src="/chotu-gully/game/assets/ui/home_chotu_still.jpg" alt="Chotu Home Key Art" />` : ""}
    </div>
  </header>
  <main>
    <section class="stats">
      <div class="stat"><strong>10</strong><span>Old Delhi Stages</span></div>
      <div class="stat"><strong>${gdCount}</strong><span>GDScript Modules</span></div>
      <div class="stat"><strong>${shaderCount}</strong><span>Custom Shaders</span></div>
      <div class="stat"><strong>${glbCount}</strong><span>3D GLB Assets</span></div>
      <div class="stat"><strong>${conceptImgs.length}</strong><span>Concept Renders</span></div>
    </section>
    <h2>Project Documentation</h2>
    <ul class="docs">${docItems || "<li>No docs found.</li>"}</ul>
    <h2>Concept Art Preview (${Math.min(conceptImgs.length, 24)} of ${conceptImgs.length})</h2>
    <section class="grid">${galleryItems || "<p>No concept images found.</p>"}</section>
  </main>
</body>
</html>`;
}

const ALLOWED_PREFIXES = [
  "assets_concept/",
  "docs/",
  "chotu-gully/tools/",
  "chotu-gully/assets/",
  "chotu-gully/game/assets/ui/",
];

function safeResolve(pathname) {
  let decoded;
  try {
    decoded = decodeURIComponent(pathname).replace(/^\/+/, "");
  } catch {
    return null;
  }
  if (!ALLOWED_PREFIXES.some((prefix) => decoded.startsWith(prefix))) {
    return null;
  }
  const resolved = path.resolve(ROOT, decoded);
  if (!resolved.startsWith(ROOT + path.sep)) return null;
  return resolved;
}

const server = http.createServer((req, res) => {
  try {
    const parsedUrl = new URL(req.url || "/", `http://localhost:${PORT}`);
    const pathname = parsedUrl.pathname;
    const isHead = req.method === "HEAD";

    if (pathname === "/" || pathname === "/index.html") {
      const html = renderDashboard();
      res.writeHead(200, {
        "Content-Type": "text/html; charset=utf-8",
        "Content-Length": Buffer.byteLength(html),
      });
      res.end(isHead ? undefined : html);
      return;
    }

    if (pathname === "/health") {
      const body = JSON.stringify({ status: "ok" });
      res.writeHead(200, {
        "Content-Type": "application/json; charset=utf-8",
        "Content-Length": Buffer.byteLength(body),
      });
      res.end(isHead ? undefined : body);
      return;
    }

    const filePath = safeResolve(pathname);
    if (filePath && fs.existsSync(filePath)) {
      const stat = fs.statSync(filePath);
      if (stat.isFile()) {
        const ext = path.extname(filePath).toLowerCase();
        res.writeHead(200, {
          "Content-Type": MIME[ext] || "application/octet-stream",
          "Content-Length": stat.size,
        });
        if (isHead) {
          res.end();
          return;
        }
        const stream = fs.createReadStream(filePath);
        stream.on("error", () => {
          if (!res.headersSent) res.writeHead(500, { "Content-Type": "text/plain; charset=utf-8" });
          res.end("Read error");
        });
        stream.pipe(res);
        return;
      }
    }

    res.writeHead(404, { "Content-Type": "text/plain; charset=utf-8" });
    res.end(isHead ? undefined : "Not found");
  } catch (err) {
    console.error("Request error:", err);
    if (!res.headersSent) {
      res.writeHead(500, { "Content-Type": "text/plain; charset=utf-8" });
    }
    res.end("Internal server error");
  }
});

server.on("error", (err) => {
  console.error("Server error:", err);
  process.exit(1);
});

server.listen(PORT, HOST, () => {
  console.log(`Chotu: Gully of Shadows workspace server listening on http://${HOST}:${PORT}`);
});

for (const sig of ["SIGTERM", "SIGINT"]) {
  process.on(sig, () => {
    server.close(() => process.exit(0));
  });
}
