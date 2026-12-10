/**
 * Pure domain logic for Chotu Mobile — mirrors addons/gully_core/core/gully_chaos_director.gd
 * and provides deterministic filtering/search utilities for concept assets & Act I stages.
 */

export interface TensionInputs {
  /** Normalized noise level 0..1 */
  noise: number;
  /** Normalized enemy proximity threat 0..1 */
  enemyProximity: number;
  /** Normalized lighting/sightline exposure 0..1 */
  exposure: number;
  /** Normalized pacing pressure 0..1 */
  pacingPressure: number;
  /** True during a lightning flash spike (adds 0.45 exposure surge) */
  lightningFlashActive?: boolean;
  /** True during thunder roll acoustic masking (dampens noise by 65%) */
  thunderMaskActive?: boolean;
}

export interface AdaptiveStemMix {
  tanpuraDrone: number;
  bansuriSarangi: number;
  tablaPulse: number;
  chasePercussion: number;
  regime: 'Calm' | 'Stalking' | 'Alert' | 'Chase';
  fovDegrees: number;
  vignetteStrength: number;
}

export function clamp01(value: number): number {
  if (Number.isNaN(value)) return 0;
  return Math.max(0, Math.min(1, value));
}

/**
 * Exact deterministic formula from GDD v2.0 & gully_chaos_director.gd:
 * T = clamp(0.35*N + 0.25*E + 0.15*H + 0.25*P, 0, 1)
 */
export function computeTensionIndex(input: TensionInputs): number {
  const effectiveNoise = clamp01(input.noise) * (input.thunderMaskActive ? 0.35 : 1.0);
  const effectiveEnemy = clamp01(input.enemyProximity);
  const effectiveExposure = clamp01(
    clamp01(input.exposure) + (input.lightningFlashActive ? 0.45 : 0.0),
  );
  const effectivePacing = clamp01(input.pacingPressure);

  const raw =
    0.35 * effectiveNoise +
    0.25 * effectiveEnemy +
    0.15 * effectiveExposure +
    0.25 * effectivePacing;

  return Math.round((clamp01(raw) + Number.EPSILON) * 1000) / 1000;
}

/**
 * Computes the 4-stem adaptive Indian horror music mix, camera FOV tightening,
 * and tension_lens.gdshader vignette intensity from tension T in [0, 1].
 */
export function computeAdaptiveStemMix(tension: number): AdaptiveStemMix {
  const t = clamp01(tension);
  const tanpuraDrone = 1.0;
  const bansuriSarangi = Math.round(clamp01((t - 0.18) / 0.35) * 100) / 100;
  const tablaPulse = Math.round(clamp01((t - 0.42) / 0.32) * 100) / 100;
  const chasePercussion = Math.round(clamp01((t - 0.7) / 0.25) * 100) / 100;

  let regime: AdaptiveStemMix['regime'] = 'Calm';
  if (t >= 0.75) regime = 'Chase';
  else if (t >= 0.48) regime = 'Alert';
  else if (t >= 0.22) regime = 'Stalking';

  // Mirrors GullyCameraDirector: 46deg base tightening down to 39deg at max tension
  const fovDegrees = Math.round((46 - t * 7) * 10) / 10;
  const vignetteStrength = Math.round((0.18 + t * 0.54) * 100) / 100;

  return {
    tanpuraDrone,
    bansuriSarangi,
    tablaPulse,
    chasePercussion,
    regime,
    fovDegrees,
    vignetteStrength,
  };
}

export interface PromptCatalogItem {
  id: string;
  filename: string;
  title: string;
  subtitle?: string;
  folder?: string;
  relativePath?: string;
  repoPath?: string;
  publicUrl?: string | null;
  category: 'Character' | 'Enemy' | 'Prop';
  stage: number;
  viewAngle: 'Front View' | '3/4 Side View';
  status: 'Generated PNG' | 'Prompt Ready';
  prompt: string;
}

export interface FolderStat {
  folder: string;
  total: number;
  generated: number;
}

export function computeFolderStats(
  items: PromptCatalogItem[],
  folders: string[],
): FolderStat[] {
  return folders.map((folder) => {
    const inFolder = items.filter((item) => item.folder === folder);
    return {
      folder,
      total: inFolder.length,
      generated: inFolder.filter((item) => item.status === 'Generated PNG').length,
    };
  });
}

export function filterPromptCatalog(
  items: PromptCatalogItem[],
  query: string,
  category: 'All' | PromptCatalogItem['category'],
  stageFilter: number | 'All',
  folderFilter: string | 'All' = 'All',
  statusFilter: 'All' | PromptCatalogItem['status'] = 'All',
): PromptCatalogItem[] {
  const q = query.trim().toLowerCase();
  return items.filter((item) => {
    if (folderFilter !== 'All' && item.folder !== folderFilter) return false;
    if (category !== 'All' && item.category !== category) return false;
    if (stageFilter !== 'All' && item.stage !== stageFilter) return false;
    if (statusFilter !== 'All' && item.status !== statusFilter) return false;
    if (!q) return true;
    return (
      item.title.toLowerCase().includes(q) ||
      (item.subtitle ?? '').toLowerCase().includes(q) ||
      item.filename.toLowerCase().includes(q) ||
      (item.folder ?? '').toLowerCase().includes(q) ||
      item.prompt.toLowerCase().includes(q)
    );
  });
}

/**
 * Pure helper mapping world X coordinates of a stage into SVG viewport X.
 */
export function worldToSchematicX(
  worldX: number,
  stageMinX: number,
  stageMaxX: number,
  viewWidth: number,
  padX = 48,
): number {
  const span = Math.max(1, stageMaxX - stageMinX);
  const ratio = (worldX - stageMinX) / span;
  return Math.round((padX + ratio * (viewWidth - padX * 2)) * 100) / 100;
}
