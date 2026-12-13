import http from 'node:http';
import fs from 'node:fs';
import path from 'node:path';

const PORT = Number(process.env.PORT || 3000);
const ROOT = process.cwd();
const CONCEPT_DIR = path.join(ROOT, 'assets_concept');
const GODOT_DIR = path.join(ROOT, 'chotu-mobile');
const HOME_ART_PATH = path.join(GODOT_DIR, 'game', 'assets', 'ui', 'home_chotu_still.png');

const STAGE_META = [
  { id: 'stage01', num: '01', name: 'Gutter Awakening', summary: 'Wet cobbles, clay diya clue, gutter crossing, and the first shadow alley.' },
  { id: 'stage02', num: '02', name: 'Auto-Rickshaw Yard', summary: 'Grounded Delhi autos, meter-box breaker blackout, and stealth around yard cats.' },
  { id: 'stage03', num: '03', name: 'Chai Stall Boiler', summary: 'Copper steam valves, kulhad alcoves, push crates, and the towering Chai Giant.' },
  { id: 'stage04', num: '04', name: 'Halwai Spice Loft', summary: 'Marble sweet slabs, swinging spice sacks, and simmering copper milk cauldrons.' },
  { id: 'stage05', num: '05', name: 'Tailor Bazaar Alley', summary: 'Billowing wet saris, cast-iron treadles, mannequins, and pigeon rafters.' },
  { id: 'stage06', num: '06', name: 'Monsoon Rooftop Wires', summary: 'Roadster bicycle climb, tangled Old Delhi utility poles, and jharokha balconies.' },
  { id: 'stage07', num: '07', name: 'Clothesline Crossing', summary: 'Wind-whipped rooftop spans, tin overhangs, and rooftop bandar patrols.' },
  { id: 'stage08', num: '08', name: 'Flooded Courtyard', summary: 'Submerged debris rafts, lantern reflections, and swirling monsoon torrents.' },
  { id: 'stage09', num: '09', name: 'Clocktower Ascent', summary: 'Iron catwalks, storm lightning, and the towering Colossus silhouette.' },
  { id: 'stage10', num: '10', name: 'The Haveli Beacon', summary: 'Final climb toward the warm golden window at the end of Old Delhi.' },
];

const MIME_TYPES: Record<string, string> = {
  '.png': 'image/png',
  '.jpg': 'image/jpeg',
  '.jpeg': 'image/jpeg',
  '.webp': 'image/webp',
  '.svg': 'image/svg+xml',
  '.json': 'application/json; charset=utf-8',
};

function formatAssetTitle(filename: string): string {
  return filename
    .replace(/\.(png|jpg|jpeg|webp)$/i, '')
    .replace(/^s\d+_/i, '')
    .replace(/_(34|front|side|back)$/i, '')
    .split('_')
    .filter(Boolean)
    .map((part) => part.charAt(0).toUpperCase() + part.slice(1))
    .join(' ');
}

function scanConceptCatalog() {
  const groups: Array<{
    id: string;
    label: string;
    items: Array<{ id: string; title: string; group: string; groupLabel: string; url: string; file: string }>;
  }> = [];

  const folderOrder = [
    { dir: 'characters', label: 'Characters' },
    { dir: 'enemies', label: 'Enemies' },
    ...STAGE_META.map((s) => ({ dir: s.id, label: `Stage ${s.num}` })),
  ];

  let totalAssets = 0;

  for (const entry of folderOrder) {
    const absDir = path.join(CONCEPT_DIR, entry.dir);
    if (!fs.existsSync(absDir) || !fs.statSync(absDir).isDirectory()) continue;
    const files = fs
      .readdirSync(absDir)
      .filter((f) => /\.(png|jpg|jpeg|webp)$/i.test(f))
      .sort();

    if (files.length === 0) continue;

    const items = files.map((file) => ({
      id: `${entry.dir}/${file}`,
      title: formatAssetTitle(file),
      group: entry.dir,
      groupLabel: entry.label,
      url: `/media/concept/${encodeURIComponent(entry.dir)}/${encodeURIComponent(file)}`,
      file,
    }));

    totalAssets += items.length;
    groups.push({ id: entry.dir, label: entry.label, items });
  }

  let gdCount = 0;
  let shaderCount = 0;
  function walkGodot(dir: string) {
    if (!fs.existsSync(dir)) return;
    for (const dirent of fs.readdirSync(dir, { withFileTypes: true })) {
      if (dirent.name.startsWith('.')) continue;
      const full = path.join(dir, dirent.name);
      if (dirent.isDirectory()) {
        walkGodot(full);
      } else if (dirent.name.endsWith('.gd')) {
        gdCount++;
      } else if (dirent.name.endsWith('.gdshader')) {
        shaderCount++;
      }
    }
  }
  walkGodot(GODOT_DIR);

  return {
    totalAssets,
    gdCount,
    shaderCount,
    hasHomeStill: fs.existsSync(HOME_ART_PATH),
    groups,
    stages: STAGE_META.map((s) => {
      const grp = groups.find((g) => g.id === s.id);
      return { ...s, conceptCount: grp ? grp.items.length : 0 };
    }),
  };
}

function renderHtml(): string {
  return `<!doctype html>
<html lang="en">
<head>
  <meta charset="utf-8" />
  <meta name="viewport" content="width=device-width, initial-scale=1" />
  <title>Chotu Mobile — Godot 4.7 Graybox &amp; Concept Studio</title>
  <meta name="description" content="Godot 4.7+ 2.5D stealth-horror platformer project (chotu-mobile) with all 10 Old Delhi stages, shaders, and single-view concept art archive." />
  <meta property="og:title" content="Chotu Mobile — Godot 4.7 Graybox &amp; Concept Studio" />
  <meta property="og:description" content="Godot 4.7+ 2.5D stealth-horror platformer project (chotu-mobile) with all 10 Old Delhi stages, shaders, and single-view concept art archive." />
  <link rel="preconnect" href="https://fonts.googleapis.com" />
  <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin />
  <link href="https://fonts.googleapis.com/css2?family=Playfair+Display:ital,wght@0,500;0,600;0,700;1,400&family=Plus+Jakarta+Sans:wght@400;500;600&display=swap" rel="stylesheet" />
  <style>
    :root {
      --bg: #050506;
      --surface: #0e1014;
      --surface-elev: #15181f;
      --border: rgba(255, 255, 255, 0.09);
      --text: #f3f1eb;
      --muted: #9da3ae;
      --accent: #e8b84b;
      --accent-soft: rgba(232, 184, 75, 0.14);
    }
    * { box-sizing: border-box; }
    html { scroll-behavior: smooth; }
    body {
      margin: 0;
      background: var(--bg);
      color: var(--text);
      font-family: 'Plus Jakarta Sans', system-ui, -apple-system, sans-serif;
      font-size: 15px;
      line-height: 1.6;
      letter-spacing: 0.01em;
      -webkit-font-smoothing: antialiased;
    }
    a { color: inherit; text-decoration: none; }
    button { font-family: inherit; cursor: pointer; }
    button:focus-visible, a:focus-visible {
      outline: 2px solid var(--accent);
      outline-offset: 3px;
    }

    /* 3-Zone Top Bar Contract */
    .topbar {
      position: sticky;
      top: 0;
      z-index: 40;
      display: flex;
      align-items: center;
      justify-content: space-between;
      gap: 32px;
      padding: 18px 40px;
      background: rgba(5, 5, 6, 0.86);
      backdrop-filter: blur(12px);
      border-bottom: 1px solid var(--border);
    }
    .brand {
      font-family: 'Playfair Display', Georgia, serif;
      font-size: 22px;
      font-weight: 600;
      letter-spacing: 0.14em;
      white-space: nowrap;
      flex-shrink: 0;
    }
    .nav {
      display: flex;
      align-items: center;
      gap: 28px;
      font-size: 14px;
      color: var(--muted);
    }
    .nav a {
      white-space: nowrap;
      flex-shrink: 0;
      transition: color 180ms ease;
    }
    .nav a:hover { color: var(--text); text-decoration: underline; text-underline-offset: 6px; }
    .topbar-cta {
      padding: 10px 20px;
      background: var(--accent);
      color: #09090b;
      border: 0;
      border-radius: 6px;
      font-size: 13px;
      font-weight: 600;
      white-space: nowrap;
      flex-shrink: 0;
      transition: transform 160ms ease, opacity 160ms ease;
    }
    .topbar-cta:hover { opacity: 0.92; transform: translateY(-1px); }

    /* Hero Full-Bleed Monsoon Portrait */
    .hero {
      position: relative;
      min-height: 78vh;
      display: flex;
      align-items: flex-end;
      overflow: hidden;
      border-bottom: 1px solid var(--border);
      background: #07090d;
    }
    .hero-img {
      position: absolute;
      inset: 0;
      width: 100%;
      height: 100%;
      object-fit: cover;
      object-position: center 32%;
    }
    .hero-scrim {
      position: absolute;
      inset: 0;
      background:
        linear-gradient(90deg, rgba(5, 5, 6, 0.92) 0%, rgba(5, 5, 6, 0.58) 48%, rgba(5, 5, 6, 0.14) 100%),
        linear-gradient(180deg, rgba(5, 5, 6, 0.20) 0%, rgba(5, 5, 6, 0.08) 55%, rgba(5, 5, 6, 0.96) 100%);
    }
    .hero-inner {
      position: relative;
      z-index: 2;
      width: 100%;
      max-width: 1240px;
      margin: 0 auto;
      padding: 96px 40px 64px;
    }
    .hero-title {
      margin: 0 0 20px;
      font-family: 'Playfair Display', Georgia, serif;
      font-size: clamp(3.2rem, 6.2vw, 5.4rem);
      font-weight: 600;
      line-height: 1.02;
      letter-spacing: 0.14em;
      text-wrap: balance;
    }
    .hero-quote {
      margin: 0 0 12px;
      max-width: 560px;
      font-family: 'Playfair Display', Georgia, serif;
      font-style: italic;
      font-size: clamp(1.1rem, 1.8vw, 1.38rem);
      line-height: 1.55;
      color: #e9e4d7;
    }
    .hero-attribution {
      margin: 0 0 36px;
      font-size: 13px;
      color: var(--muted);
      letter-spacing: 0.06em;
    }
    .hero-actions {
      display: flex;
      align-items: center;
      gap: 20px;
      flex-wrap: wrap;
    }
    .btn-primary {
      display: inline-flex;
      align-items: center;
      padding: 12px 24px;
      background: var(--accent);
      color: #09090b;
      border-radius: 6px;
      font-weight: 600;
      font-size: 14px;
      white-space: nowrap;
      transition: transform 160ms ease, opacity 160ms ease;
    }
    .btn-primary:hover { opacity: 0.92; transform: translateY(-1px); }
    .btn-text {
      color: var(--text);
      font-size: 14px;
      font-weight: 500;
      padding: 10px 4px;
      border-bottom: 1px solid rgba(243, 241, 235, 0.35);
      white-space: nowrap;
      transition: border-color 160ms ease, color 160ms ease;
    }
    .btn-text:hover { color: var(--accent); border-color: var(--accent); }

    /* Container & Metrics Strip */
    .container {
      max-width: 1240px;
      margin: 0 auto;
      padding: 0 40px;
    }
    .metrics-row {
      display: grid;
      grid-template-columns: repeat(4, minmax(0, 1fr));
      gap: 24px;
      padding: 36px 0;
      border-bottom: 1px solid var(--border);
    }
    .metric-val {
      font-family: 'Playfair Display', Georgia, serif;
      font-size: 32px;
      font-weight: 600;
      font-variant-numeric: tabular-nums;
      line-height: 1.1;
      margin-bottom: 6px;
    }
    .metric-lbl {
      font-size: 13px;
      color: var(--muted);
    }

    /* Sections */
    .section {
      padding: 72px 0;
      border-bottom: 1px solid var(--border);
    }
    .section-head {
      display: flex;
      align-items: flex-end;
      justify-content: space-between;
      gap: 24px;
      margin-bottom: 32px;
      flex-wrap: wrap;
    }
    .section-title {
      margin: 0 0 8px;
      font-family: 'Playfair Display', Georgia, serif;
      font-size: clamp(1.75rem, 2.6vw, 2.25rem);
      font-weight: 600;
      line-height: 1.15;
    }
    .section-sub {
      margin: 0;
      color: var(--muted);
      font-size: 14px;
      max-width: 60ch;
    }

    /* Filter Segmented Control */
    .filter-bar {
      display: flex;
      flex-wrap: wrap;
      gap: 8px;
      margin-bottom: 28px;
    }
    .filter-btn {
      padding: 8px 16px;
      border-radius: 6px;
      border: 1px solid var(--border);
      background: transparent;
      color: var(--muted);
      font-size: 13px;
      font-weight: 500;
      white-space: nowrap;
      transition: background 150ms ease, color 150ms ease, border-color 150ms ease;
    }
    .filter-btn:hover { color: var(--text); border-color: rgba(255, 255, 255, 0.24); }
    .filter-btn.active {
      background: var(--accent);
      color: #09090b;
      border-color: var(--accent);
      font-weight: 600;
    }

    /* Gallery Grid */
    .gallery-grid {
      display: grid;
      grid-template-columns: repeat(4, minmax(0, 1fr));
      gap: 24px;
    }
    .asset-card {
      background: var(--surface);
      border: 1px solid var(--border);
      border-radius: 12px;
      overflow: hidden;
      padding: 0;
      text-align: left;
      color: inherit;
      display: flex;
      flex-direction: column;
      transition: transform 180ms cubic-bezier(0.16, 1, 0.3, 1), border-color 180ms ease;
    }
    .asset-card:hover {
      transform: translateY(-3px);
      border-color: rgba(232, 184, 75, 0.45);
    }
    .asset-media {
      aspect-ratio: 4 / 3;
      width: 100%;
      background: #101418;
      display: flex;
      align-items: center;
      justify-content: center;
      overflow: hidden;
      position: relative;
    }
    .asset-media img {
      width: 100%;
      height: 100%;
      object-fit: contain;
      display: block;
    }
    .asset-body {
      padding: 16px;
    }
    .asset-title {
      margin: 0 0 4px;
      font-size: 15px;
      font-weight: 600;
      line-height: 1.3;
      color: var(--text);
    }
    .asset-meta {
      margin: 0;
      font-size: 12px;
      color: var(--muted);
    }

    /* Chapters Grid */
    .chapters-grid {
      display: grid;
      grid-template-columns: repeat(2, minmax(0, 1fr));
      gap: 20px;
    }
    .chapter-item {
      padding: 24px;
      background: var(--surface);
      border: 1px solid var(--border);
      border-radius: 12px;
    }
    .chapter-kicker {
      font-size: 12px;
      color: var(--muted);
      margin-bottom: 6px;
      font-variant-numeric: tabular-nums;
    }
    .chapter-name {
      margin: 0 0 8px;
      font-family: 'Playfair Display', Georgia, serif;
      font-size: 20px;
      font-weight: 600;
    }
    .chapter-desc {
      margin: 0;
      font-size: 14px;
      color: var(--muted);
    }

    /* Godot Run Instructions */
    .godot-box {
      padding: 32px;
      background: var(--surface);
      border: 1px solid var(--border);
      border-radius: 12px;
      display: grid;
      grid-template-columns: 1.2fr 1fr;
      gap: 32px;
      align-items: center;
    }
    .code-line {
      margin: 0;
      padding: 16px 20px;
      background: #08090c;
      border: 1px solid var(--border);
      border-radius: 8px;
      font-family: ui-monospace, SFMono-Regular, Menlo, monospace;
      font-size: 13px;
      color: #d6dce6;
      overflow-x: auto;
    }

    /* Lightbox */
    .lightbox {
      position: fixed;
      inset: 0;
      z-index: 80;
      background: rgba(5, 5, 6, 0.92);
      display: none;
      align-items: center;
      justify-content: center;
      padding: 32px;
    }
    .lightbox.open { display: flex; }
    .lightbox-panel {
      width: 100%;
      max-width: 960px;
      background: var(--surface);
      border: 1px solid var(--border);
      border-radius: 14px;
      overflow: hidden;
    }
    .lightbox-bar {
      display: flex;
      align-items: center;
      justify-content: space-between;
      padding: 16px 24px;
      border-bottom: 1px solid var(--border);
    }
    .lightbox-close {
      background: transparent;
      border: 1px solid var(--border);
      color: var(--text);
      width: 38px;
      height: 38px;
      border-radius: 8px;
      font-size: 18px;
    }
    .lightbox-stage {
      background: #0a0c10;
      display: flex;
      align-items: center;
      justify-content: center;
      max-height: 72vh;
      padding: 20px;
    }
    .lightbox-stage img {
      max-width: 100%;
      max-height: 66vh;
      object-fit: contain;
    }

    footer {
      padding: 40px 0;
      color: var(--muted);
      font-size: 13px;
    }
    .footer-inner {
      display: flex;
      justify-content: space-between;
      align-items: center;
      gap: 16px;
      flex-wrap: wrap;
    }

    @media (max-width: 1080px) {
      .gallery-grid { grid-template-columns: repeat(3, minmax(0, 1fr)); }
      .godot-box { grid-template-columns: 1fr; }
    }
    @media (max-width: 760px) {
      .topbar { padding: 14px 20px; gap: 16px; }
      .nav { display: none; }
      .container, .hero-inner { padding-left: 20px; padding-right: 20px; }
      .metrics-row { grid-template-columns: repeat(2, minmax(0, 1fr)); }
      .gallery-grid { grid-template-columns: repeat(2, minmax(0, 1fr)); }
      .chapters-grid { grid-template-columns: 1fr; }
    }
    @media (prefers-reduced-motion: reduce) {
      * { transition: none !important; scroll-behavior: auto !important; }
    }
  </style>
</head>
<body>
  <header class="topbar">
    <a class="brand" href="#top">CHOTU</a>
    <nav class="nav" aria-label="Primary">
      <a href="#archive">Concept Archive</a>
      <a href="#chapters">Chapters</a>
      <a href="#godot">Godot Project</a>
    </nav>
    <a class="topbar-cta" href="#archive">Explore Assets</a>
  </header>

  <main id="top">
    <section class="hero">
      <img
        class="hero-img"
        src="/media/home_chotu_still.png"
        alt="Chotu standing in a yellow raincoat beneath the monsoon night sky of Old Delhi, looking upward toward a warm Haveli window"
        referrerpolicy="no-referrer"
      />
      <div class="hero-scrim" aria-hidden="true"></div>
      <div class="hero-inner">
        <h1 class="hero-title">CHOTU</h1>
        <p class="hero-quote">"Never hurt the small, Chotu. Even in the darkest rain, the lamp at the end of the gali will guide you home."</p>
        <p class="hero-attribution">— Father</p>
        <div class="hero-actions">
          <a class="btn-primary" href="#archive">Browse Concept Art</a>
          <a class="btn-text" href="#chapters">View All 10 Chapters</a>
        </div>
      </div>
    </section>

    <div class="container">
      <section class="metrics-row" aria-label="Project Summary">
        <div>
          <div class="metric-val" id="m-assets">—</div>
          <div class="metric-lbl">Single-view concept PNGs</div>
        </div>
        <div>
          <div class="metric-val">10</div>
          <div class="metric-lbl">Playable Old Delhi stages</div>
        </div>
        <div>
          <div class="metric-val" id="m-scripts">—</div>
          <div class="metric-lbl">Godot GDScript modules</div>
        </div>
        <div>
          <div class="metric-val" id="m-shaders">—</div>
          <div class="metric-lbl">Custom monsoon shaders</div>
        </div>
      </section>

      <section class="section" id="archive">
        <div class="section-head">
          <div>
            <h2 class="section-title">Concept Art Archive</h2>
            <p class="section-sub">Single-view studio renders generated directly from the Old Delhi production bible for 3D modeling inside Godot 4.7+.</p>
          </div>
          <div class="asset-meta" id="archive-count">Loading archive…</div>
        </div>
        <div class="filter-bar" id="filter-bar" role="tablist" aria-label="Filter concept art"></div>
        <div class="gallery-grid" id="gallery-grid"></div>
      </section>

      <section class="section" id="chapters">
        <div class="section-head">
          <div>
            <h2 class="section-title">Ten Chapters of Old Delhi</h2>
            <p class="section-sub">All ten chapters are currently unlocked for testing inside the core Godot project.</p>
          </div>
        </div>
        <div class="chapters-grid" id="chapters-grid"></div>
      </section>

      <section class="section" id="godot">
        <div class="godot-box">
          <div>
            <h2 class="section-title">Core Godot 4.7+ Project</h2>
            <p class="section-sub">The playable game lives exclusively inside the native Godot workspace with full 2.5D/4D character locomotion, 49 procedural poses, Jolt physics collision, and monsoon lighting.</p>
          </div>
          <pre class="code-line">Open chotu-mobile/project.godot in Godot 4.7+
Run Main Scene: res://game/ui/main_menu.tscn</pre>
        </div>
      </section>
    </div>
  </main>

  <footer>
    <div class="container footer-inner">
      <span>Chotu Mobile · Godot 4.7+ Studio Companion</span>
      <span>Core game in chotu-mobile/ · Concept catalog in assets_concept/</span>
    </div>
  </footer>

  <div class="lightbox" id="lightbox" role="dialog" aria-modal="true" aria-labelledby="lb-title">
    <div class="lightbox-panel">
      <div class="lightbox-bar">
        <div>
          <div class="asset-title" id="lb-title">Asset</div>
          <div class="asset-meta" id="lb-meta"></div>
        </div>
        <button class="lightbox-close" id="lb-close" type="button" aria-label="Close preview">×</button>
      </div>
      <div class="lightbox-stage">
        <img id="lb-img" alt="" referrerpolicy="no-referrer" />
      </div>
    </div>
  </div>

  <script>
    let catalog = null;
    let activeGroup = 'all';

    const filterBar = document.getElementById('filter-bar');
    const galleryGrid = document.getElementById('gallery-grid');
    const chaptersGrid = document.getElementById('chapters-grid');
    const archiveCount = document.getElementById('archive-count');
    const lightbox = document.getElementById('lightbox');
    const lbImg = document.getElementById('lb-img');
    const lbTitle = document.getElementById('lb-title');
    const lbMeta = document.getElementById('lb-meta');

    function openLightbox(item) {
      lbImg.src = item.url;
      lbImg.alt = item.title;
      lbTitle.textContent = item.title;
      lbMeta.textContent = item.groupLabel + ' · ' + item.file;
      lightbox.classList.add('open');
    }

    function closeLightbox() {
      lightbox.classList.remove('open');
      lbImg.removeAttribute('src');
    }

    document.getElementById('lb-close').addEventListener('click', closeLightbox);
    lightbox.addEventListener('click', (e) => { if (e.target === lightbox) closeLightbox(); });
    window.addEventListener('keydown', (e) => { if (e.key === 'Escape') closeLightbox(); });

    function renderFilters() {
      filterBar.innerHTML = '';
      const tabs = [{ id: 'all', label: 'All (' + catalog.totalAssets + ')' }].concat(
        catalog.groups.map((g) => ({ id: g.id, label: g.label + ' (' + g.items.length + ')' }))
      );
      for (const tab of tabs) {
        const btn = document.createElement('button');
        btn.type = 'button';
        btn.className = 'filter-btn' + (activeGroup === tab.id ? ' active' : '');
        btn.textContent = tab.label;
        btn.addEventListener('click', () => {
          activeGroup = tab.id;
          renderFilters();
          renderGallery();
        });
        filterBar.appendChild(btn);
      }
    }

    function renderGallery() {
      const items = activeGroup === 'all'
        ? catalog.groups.flatMap((g) => g.items)
        : (catalog.groups.find((g) => g.id === activeGroup)?.items || []);
      archiveCount.textContent = items.length + ' assets shown';
      galleryGrid.innerHTML = '';
      for (const item of items) {
        const btn = document.createElement('button');
        btn.type = 'button';
        btn.className = 'asset-card';
        btn.addEventListener('click', () => openLightbox(item));

        const media = document.createElement('div');
        media.className = 'asset-media';
        const img = document.createElement('img');
        img.src = item.url;
        img.alt = item.title;
        img.loading = 'lazy';
        img.referrerPolicy = 'no-referrer';
        media.appendChild(img);

        const body = document.createElement('div');
        body.className = 'asset-body';
        const h3 = document.createElement('h3');
        h3.className = 'asset-title';
        h3.textContent = item.title;
        const meta = document.createElement('p');
        meta.className = 'asset-meta';
        meta.textContent = item.groupLabel + ' · ' + item.file;
        body.append(h3, meta);

        btn.append(media, body);
        galleryGrid.appendChild(btn);
      }
    }

    function renderChapters() {
      chaptersGrid.innerHTML = '';
      for (const st of catalog.stages) {
        const card = document.createElement('article');
        card.className = 'chapter-item';
        const kicker = document.createElement('div');
        kicker.className = 'chapter-kicker';
        kicker.textContent = 'Chapter ' + st.num + ' · ' + (st.conceptCount > 0 ? st.conceptCount + ' / 10 concept PNGs' : 'Godot scene ready');
        const title = document.createElement('h3');
        title.className = 'chapter-name';
        title.textContent = st.name;
        const desc = document.createElement('p');
        desc.className = 'chapter-desc';
        desc.textContent = st.summary;
        card.append(kicker, title, desc);
        chaptersGrid.appendChild(card);
      }
    }

    fetch('/api/catalog')
      .then((r) => r.json())
      .then((data) => {
        catalog = data;
        document.getElementById('m-assets').textContent = String(data.totalAssets);
        document.getElementById('m-scripts').textContent = String(data.gdCount);
        document.getElementById('m-shaders').textContent = String(data.shaderCount);
        renderFilters();
        renderGallery();
        renderChapters();
      })
      .catch(() => {
        archiveCount.textContent = 'Unable to load catalog.';
      });
  </script>
</body>
</html>`;
}

const server = http.createServer((req, res) => {
  const urlObj = new URL(req.url || '/', `http://localhost:${PORT}`);
  const pathname = urlObj.pathname;

  if (pathname === '/' || pathname === '/index.html') {
    res.writeHead(200, { 'Content-Type': 'text/html; charset=utf-8' });
    res.end(renderHtml());
    return;
  }

  if (pathname === '/api/catalog') {
    const payload = JSON.stringify(scanConceptCatalog());
    res.writeHead(200, { 'Content-Type': 'application/json; charset=utf-8' });
    res.end(payload);
    return;
  }

  if (pathname === '/media/home_chotu_still.png') {
    if (fs.existsSync(HOME_ART_PATH)) {
      res.writeHead(200, { 'Content-Type': 'image/png', 'Cache-Control': 'public, max-age=300' });
      fs.createReadStream(HOME_ART_PATH).pipe(res);
      return;
    }
    res.writeHead(404);
    res.end('Not found');
    return;
  }

  if (pathname.startsWith('/media/concept/')) {
    const rel = pathname.slice('/media/concept/'.length);
    const decoded = rel
      .split('/')
      .map((seg) => decodeURIComponent(seg))
      .join(path.sep);
    const resolved = path.resolve(CONCEPT_DIR, decoded);
    if (!resolved.startsWith(CONCEPT_DIR + path.sep) || !fs.existsSync(resolved) || !fs.statSync(resolved).isFile()) {
      res.writeHead(404);
      res.end('Not found');
      return;
    }
    const ext = path.extname(resolved).toLowerCase();
    res.writeHead(200, {
      'Content-Type': MIME_TYPES[ext] || 'application/octet-stream',
      'Cache-Control': 'public, max-age=300',
    });
    fs.createReadStream(resolved).pipe(res);
    return;
  }

  res.writeHead(404, { 'Content-Type': 'text/plain; charset=utf-8' });
  res.end('Not found');
});

server.listen(PORT, '0.0.0.0', () => {
  console.log(`Chotu Studio dev server running at http://localhost:${PORT}`);
});
