#!/usr/bin/env node
/**
 * Batch Single-View Green-Screen PNG Generator for Chotu Mobile (All 111 Assets)
 *
 * Reads assets_concept/manifest.json and generates any missing PNGs into their
 * exact stage-wise folders (characters/, enemies/, stage01/ .. stage10/).
 *
 * Usage:
 *   GEMINI_API_KEY="your-key" node scripts/generate_all_concept_assets.mjs
 *   GEMINI_API_KEY="your-key" node scripts/generate_all_concept_assets.mjs --folder=stage01
 *   GEMINI_API_KEY="your-key" node scripts/generate_all_concept_assets.mjs --limit=10
 */

import fs from 'node:fs';
import path from 'node:path';
import { GoogleGenAI } from '@google/genai';

const apiKey = process.env.GEMINI_API_KEY;
if (!apiKey) {
  console.error('Error: Set GEMINI_API_KEY in your environment before running this batch generator.');
  process.exit(1);
}

const args = process.argv.slice(2);
const folderArg = args.find((a) => a.startsWith('--folder='))?.split('=')[1] ?? null;
const limitArg = Number(args.find((a) => a.startsWith('--limit='))?.split('=')[1] ?? '0');

const rootDir = path.resolve(import.meta.dirname, '..');
const conceptDir = path.join(rootDir, 'assets_concept');
const manifestPath = path.join(conceptDir, 'manifest.json');
const manifest = JSON.parse(fs.readFileSync(manifestPath, 'utf-8'));

const ai = new GoogleGenAI({ apiKey });

let generatedNow = 0;
let skipped = 0;

for (const asset of manifest.assets) {
  if (folderArg && asset.folder !== folderArg) continue;
  const outPath = path.join(conceptDir, asset.relativePath);
  fs.mkdirSync(path.dirname(outPath), { recursive: true });

  if (fs.existsSync(outPath)) {
    skipped += 1;
    continue;
  }

  if (limitArg > 0 && generatedNow >= limitArg) {
    break;
  }

  console.log(`[Generating] ${asset.relativePath} (${asset.viewAngle})...`);
  try {
    const response = await ai.models.generateContent({
      model: 'gemini-3.1-flash-lite-image',
      contents: asset.prompt,
      config: {
        responseModalities: ['IMAGE'],
      },
    });

    const parts = response.candidates?.[0]?.content?.parts ?? [];
    const imgPart = parts.find((p) => p.inlineData?.data);
    if (!imgPart?.inlineData?.data) {
      console.error(`  -> No image payload returned for ${asset.id}`);
      continue;
    }

    const buffer = Buffer.from(imgPart.inlineData.data, 'base64');
    fs.writeFileSync(outPath, buffer);
    asset.status = 'Generated PNG';
    generatedNow += 1;
    console.log(`  -> Saved ${asset.relativePath} (${buffer.length} bytes)`);
  } catch (err) {
    console.error(`  -> Failed ${asset.id}:`, err?.message ?? err);
  }
}

manifest.generatedCount = manifest.assets.filter((a) =>
  fs.existsSync(path.join(conceptDir, a.relativePath)),
).length;
fs.writeFileSync(manifestPath, JSON.stringify(manifest, null, 2));

console.log(`Done. Generated: ${generatedNow}, Already existed: ${skipped}, Total ready: ${manifest.generatedCount}/${manifest.totalAssets}`);
