import http from "node:http";
import fs from "node:fs";
import path from "node:path";
import { fileURLToPath } from "node:url";

const ROOT = path.dirname(fileURLToPath(import.meta.url));
const PORT = Number(process.env.PORT || 3000);
const HOST = "0.0.0.0";

const MIME = {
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
  const godotDir = path.join(ROOT, "chotu-mobile");
  const docsDir = path.join(ROOT, "docs");
  const conceptsDir = path.join(ROOT, "assets_concept");

  const gdCount = countFiles(godotDir, (n) => n.endsWith(".gd"));
  const shaderCount = countFiles(godotDir, (n) => n.endsWith(".gdshader"));
  const glbCount = countFiles(godotDir, (n) => n.endsWith(".glb"));
  const conceptImgs = listFiles(conceptsDir, ROOT, (n) => /\.(png|jpg|jpeg|webp)$/i.test(n));
  const docFiles = listFiles(docsDir, ROOT, (n) => n.endsWith(".md"));

  const title = "Chotu Mobile — Godot 4.7 Graybox & Concept Studio";
  const desc =
    "Godot 4.7+ 2.5D stealth-horror platformer graybox project (chotu-mobile) with all 10 Old Delhi stages, 8-bus SFX architecture, shaders, and single-view green-screen concept PNGs.";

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
      padding: 28px 32px 20px;
      border-bottom: 1px solid rgba(242, 184, 82, 0.22);
      background: linear-gradient(180deg, #111827 0%, #0a0d14 100%);
    }
    .eyebrow {
      font-size: 11px;
      letter-spacing: 0.18em;
      text-transform: uppercase;
      color: #f2b852;
      margin: 0 0 6px;
    }
    h1 { margin: 0 0 8px; font-size: 26px; font-weight: 600; }
    p.sub { margin: 0; color: #9aa4b6; max-width: 72ch; font-size: 14px; }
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
    <p class="eyebrow">Godot 4.7+ Native Project Workspace</p>
    <h1>Chotu Mobile</h1>
    <p class="sub">Open <code>chotu-mobile/project.godot</code> in Godot 4.7+ to playtest the 2.5D Old Delhi stealth-horror game. Browse your documentation and concept art below.</p>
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

function safeResolve(urlPath) {
  const decoded = decodeURIComponent(urlPath.split("?")[0]).replace(/^\/+/, "");
  if (!decoded.startsWith("assets_concept/") && !decoded.startsWith("docs/")) {
    return null;
  }
  const resolved = path.resolve(ROOT, decoded);
  if (!resolved.startsWith(ROOT + path.sep)) return null;
  return resolved;
}

const server = http.createServer((req, res) => {
  const urlPath = req.url || "/";
  if (urlPath === "/" || urlPath === "/index.html") {
    res.writeHead(200, { "Content-Type": "text/html; charset=utf-8" });
    res.end(renderDashboard());
    return;
  }
  if (urlPath === "/health") {
    res.writeHead(200, { "Content-Type": "application/json" });
    res.end(JSON.stringify({ status: "ok" }));
    return;
  }
  const filePath = safeResolve(urlPath);
  if (filePath && fs.existsSync(filePath) && fs.statSync(filePath).isFile()) {
    const ext = path.extname(filePath).toLowerCase();
    res.writeHead(200, { "Content-Type": MIME[ext] || "application/octet-stream" });
    fs.createReadStream(filePath).pipe(res);
    return;
  }
  res.writeHead(404, { "Content-Type": "text/plain; charset=utf-8" });
  res.end("Not found");
});

server.listen(PORT, HOST, () => {
  console.log(`Chotu Mobile workspace server listening on http://${HOST}:${PORT}`);
});
