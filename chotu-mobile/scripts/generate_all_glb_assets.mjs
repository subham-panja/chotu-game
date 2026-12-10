#!/usr/bin/env node
/**
 * Batch GLB Generator via Hyper3D Rodin MCP for Chotu Mobile
 *
 * Mirrors assets_concept/<folder>/<name>.png -> assets/<folder>/<name>.glb
 * using assets_concept/manifest.json.
 *
 * Features:
 *   - tier: "Gen-2.5-Extreme-Low", mesh_mode: "Quad", quality_override: 10000 (10k faces)
 *   - Non-living Props (category === "Prop"): static GLB only (no rigging, no animations)
 *   - Living Characters & Enemies: species-matched skeleton + 5 animations, automatically
 *     renamed inside the downloaded .glb to clean engine names (idle, walk, run, etc.)
 *
 * Usage:
 *   HYPER3D_TOKEN="your-bearer-token" node scripts/generate_all_glb_assets.mjs --id=dog_stalker
 *   HYPER3D_TOKEN="your-bearer-token" node scripts/generate_all_glb_assets.mjs --folder=enemies
 *   HYPER3D_TOKEN="your-bearer-token" node scripts/generate_all_glb_assets.mjs --folder=stage01 --limit=5
 *   node scripts/generate_all_glb_assets.mjs --dry-run
 */

import fs from 'node:fs';
import path from 'node:path';

const MCP_URL = process.env.HYPER3D_MCP_URL ?? 'https://api.hyper3d.com/api/mcp';
const TOKEN = process.env.HYPER3D_TOKEN ?? process.env.HYPER3D_API_KEY ?? '';

const RIG_PROFILES = {
  human: {
    bone_template: 'human',
    animations: {
      human_000093: 'idle',
      human_000089: 'walk',
      human_000067: 'sprint',
      human_000073: 'crouch_walk',
      human_000019: 'jump',
    },
  },
  canine: {
    bone_template: 'quadruped',
    animations: {
      canine_000001: 'idle',
      canine_000007: 'walk',
      canine_000002: 'run',
      canine_000021: 'sneak',
      canine_000015: 'attack',
    },
  },
  rodent: {
    bone_template: 'quadruped',
    animations: {
      rodentia_000027: 'idle',
      rodentia_000007: 'walk',
      rodentia_000002: 'run',
      rodentia_000014: 'jump',
      rodentia_000004: 'sniff',
    },
  },
  bird: {
    bone_template: 'bird',
    animations: {
      bird_000004: 'idle',
      bird_000006: 'walk',
      bird_000000: 'takeoff',
      bird_000001: 'fly',
      bird_000002: 'glide',
    },
  },
};

const ASSET_RIG_MAP = {
  chotu_diya: 'human',
  chai_stall_giant: 'human',
  giant_sweeper: 'human',
  giant_colossus: 'human',
  dog_stalker: 'canine',
  alley_cat: 'canine',
  rooftop_bandar: 'canine',
  rat_swarm: 'rodent',
  drain_swarm: 'rodent',
  crow_sentry: 'bird',
  pigeon_flock: 'bird',
};

const args = process.argv.slice(2);
const getArg = (prefix) => args.find((a) => a.startsWith(prefix))?.slice(prefix.length) ?? null;
const folderArg = getArg('--folder=');
const idArg = getArg('--id=');
const limitArg = Number(getArg('--limit=') ?? '0');
const tierArg = getArg('--tier=') ?? 'Gen-2.5-Extreme-Low';
const facesArg = Number(getArg('--faces=') ?? '10000');
const dryRun = args.includes('--dry-run');
const skipRig = args.includes('--skip-rig');

if (!dryRun && !TOKEN) {
  console.error('Error: Set HYPER3D_TOKEN (OAuth bearer token or API key) or pass --dry-run.');
  process.exit(1);
}

const rootDir = path.resolve(import.meta.dirname, '..');
const conceptDir = path.join(rootDir, 'assets_concept');
const assetsDir = path.join(rootDir, 'assets');
const manifestPath = path.join(conceptDir, 'manifest.json');
const manifest = JSON.parse(fs.readFileSync(manifestPath, 'utf-8'));

let rpcId = 1;

async function callMcpTool(name, toolArgs) {
  const res = await fetch(MCP_URL, {
    method: 'POST',
    headers: {
      'Content-Type': 'application/json',
      Accept: 'application/json, text/event-stream',
      Authorization: `Bearer ${TOKEN}`,
    },
    body: JSON.stringify({
      jsonrpc: '2.0',
      id: rpcId++,
      method: 'tools/call',
      params: { name, arguments: toolArgs },
    }),
  });

  if (!res.ok) {
    const body = await res.text();
    throw new Error(`MCP HTTP ${res.status} (${name}): ${body}`);
  }

  const contentType = res.headers.get('content-type') ?? '';
  let payload;
  if (contentType.includes('text/event-stream')) {
    const text = await res.text();
    const dataLines = text
      .split('\n')
      .filter((line) => line.startsWith('data:'))
      .map((line) => line.slice(5).trim())
      .filter(Boolean);
    payload = JSON.parse(dataLines[dataLines.length - 1]);
  } else {
    payload = await res.json();
  }

  if (payload.error) {
    throw new Error(`MCP error (${name}): ${JSON.stringify(payload.error)}`);
  }

  const textPart = payload.result?.content?.find((c) => c.type === 'text')?.text;
  return textPart ? JSON.parse(textPart) : payload.result;
}

async function waitForGeneration(generationId) {
  for (;;) {
    const status = await callMcpTool('rodin_wait', {
      generation_id: generationId,
      timeout_seconds: 45,
    });
    if (status.status === 'completed') return status;
    if (status.status === 'failed' || status.status === 'canceled') {
      throw new Error(`Generation ${generationId} ended with status: ${status.status}`);
    }
  }
}

async function uploadConceptImage(pngPath) {
  const bytes = fs.readFileSync(pngPath);
  const { uploads } = await callMcpTool('rodin_create_uploads', {
    kind: 'image',
    files: [{ filename: path.basename(pngPath), size_bytes: bytes.length }],
  });
  const upload = uploads[0];
  const putRes = await fetch(upload.upload_url, {
    method: upload.method ?? 'PUT',
    headers: upload.headers ?? { 'Content-Type': 'application/octet-stream' },
    body: bytes,
  });
  if (!putRes.ok) {
    throw new Error(`Upload PUT failed (${putRes.status}) for ${pngPath}`);
  }
  return upload.upload_id;
}

async function downloadBestGlb(generationId, outGlbPath) {
  const result = await callMcpTool('rodin_get_result', { generation_id: generationId });
  const files = result.files ?? [];
  const glbFile =
    files.find((f) => f.name === 'base_basic_shaded.glb') ??
    files.find((f) => f.name === 'base_basic_pbr.glb') ??
    files.find((f) => f.name?.endsWith('.glb'));

  if (!glbFile?.url) {
    throw new Error(`No .glb output returned for ${generationId}`);
  }

  const dlRes = await fetch(glbFile.url);
  if (!dlRes.ok) {
    throw new Error(`Download failed (${dlRes.status}) for ${glbFile.name}`);
  }
  const buf = Buffer.from(await dlRes.arrayBuffer());
  fs.mkdirSync(path.dirname(outGlbPath), { recursive: true });
  fs.writeFileSync(outGlbPath, buf);
  return buf.length;
}

function renameGlbAnimations(glbPath, renameMap) {
  const data = fs.readFileSync(glbPath);
  const magic = data.subarray(0, 4).toString('ascii');
  const version = data.readUInt32LE(4);
  if (magic !== 'glTF' || version !== 2) {
    throw new Error(`Invalid glTF 2.0 binary: ${glbPath}`);
  }

  const jsonLen = data.readUInt32LE(12);
  const jsonType = data.subarray(16, 20).toString('ascii');
  if (jsonType !== 'JSON') {
    throw new Error(`Missing JSON chunk in GLB: ${glbPath}`);
  }

  const gltf = JSON.parse(data.subarray(20, 20 + jsonLen).toString('utf-8'));
  const rest = data.subarray(20 + jsonLen);

  for (const anim of gltf.animations ?? []) {
    if (anim.name && renameMap[anim.name]) {
      anim.name = renameMap[anim.name];
    }
  }

  const rawJson = Buffer.from(JSON.stringify(gltf), 'utf-8');
  const padLen = (4 - (rawJson.length % 4)) % 4;
  const paddedJson = padLen > 0 ? Buffer.concat([rawJson, Buffer.alloc(padLen, 0x20)]) : rawJson;

  const header = Buffer.alloc(20);
  header.write('glTF', 0, 4, 'ascii');
  header.writeUInt32LE(2, 4);
  header.writeUInt32LE(20 + paddedJson.length + rest.length, 8);
  header.writeUInt32LE(paddedJson.length, 12);
  header.write('JSON', 16, 4, 'ascii');

  fs.writeFileSync(glbPath, Buffer.concat([header, paddedJson, rest]));
  return (gltf.animations ?? []).map((a) => a.name);
}

function getRigConfig(asset) {
  if (skipRig || asset.category === 'Prop') return null;

  let profileKey = ASSET_RIG_MAP[asset.id] ?? null;
  if (!profileKey) {
    const label = `${asset.id} ${asset.title}`.toLowerCase();
    if (/(crow|pigeon|bird|hawk|eagle)/.test(label)) profileKey = 'bird';
    else if (/(rat|mouse|rodent)/.test(label)) profileKey = 'rodent';
    else if (/(dog|cat|bandar|monkey|wolf|fox)/.test(label)) profileKey = 'canine';
    else if (asset.category === 'Character' || /(giant|human|colossus|sweeper)/.test(label)) profileKey = 'human';
  }

  if (!profileKey || !RIG_PROFILES[profileKey]) return null;
  const profile = RIG_PROFILES[profileKey];
  return {
    profileKey,
    bone_template: profile.bone_template,
    animation_preset: Object.keys(profile.animations),
    renameMap: profile.animations,
  };
}

let generatedNow = 0;
let skipped = 0;

for (const asset of manifest.assets) {
  if (folderArg && asset.folder !== folderArg) continue;
  if (idArg && asset.id !== idArg) continue;

  const conceptPngPath = path.join(conceptDir, asset.relativePath);
  if (!fs.existsSync(conceptPngPath)) {
    continue;
  }

  const glbRelPath = asset.relativePath.replace(/\.[^.]+$/, '.glb');
  const outGlbPath = path.join(assetsDir, glbRelPath);

  if (fs.existsSync(outGlbPath)) {
    skipped += 1;
    continue;
  }

  if (limitArg > 0 && generatedNow >= limitArg) {
    break;
  }

  const rigConfig = getRigConfig(asset);
  if (dryRun) {
    const animNames = rigConfig ? Object.values(rigConfig.renameMap).join(',') : 'none (static prop)';
    console.log(
      `[Dry Run] ${asset.relativePath} -> assets/${glbRelPath} | tier=${tierArg}, mesh=Quad, faces=${facesArg} | ` +
        (rigConfig ? `rig=${rigConfig.bone_template} (${rigConfig.profileKey}): [${animNames}]` : animNames),
    );
    generatedNow += 1;
    continue;
  }

  console.log(`[Generating GLB] ${asset.relativePath} -> assets/${glbRelPath}...`);
  try {
    const uploadId = await uploadConceptImage(conceptPngPath);
    const gen = await callMcpTool('rodin_generate', {
      reference_upload_ids: [uploadId],
      prompt: asset.title,
      tier: tierArg,
      mesh_mode: 'Quad',
      quality_override: facesArg,
      geometry_file_format: 'glb',
    });
    await waitForGeneration(gen.generation_id);

    let finalGenerationId = gen.generation_id;
    if (rigConfig) {
      console.log(
        `  -> Rigging (${rigConfig.bone_template}/${rigConfig.profileKey}) + ${rigConfig.animation_preset.length} animations...`,
      );
      const rig = await callMcpTool('rodin_generate_rigging', {
        asset_id: gen.generation_id,
        bone_template: rigConfig.bone_template,
        geometry_file_format: 'glb',
        in_place: true,
        animation_preset: rigConfig.animation_preset,
      });
      await waitForGeneration(rig.generation_id);
      finalGenerationId = rig.generation_id;
    }

    const bytes = await downloadBestGlb(finalGenerationId, outGlbPath);
    if (rigConfig) {
      const renamed = renameGlbAnimations(outGlbPath, rigConfig.renameMap);
      console.log(`  -> Renamed GLB animations: [${renamed.join(', ')}]`);
    }
    generatedNow += 1;
    console.log(`  -> Saved assets/${glbRelPath} (${bytes} bytes)`);
  } catch (err) {
    console.error(`  -> Failed ${asset.id}:`, err?.message ?? err);
  }
}

console.log(`Done. Generated: ${generatedNow}, Already existed: ${skipped}`);
