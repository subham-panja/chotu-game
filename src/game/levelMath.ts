import { DEPTH_ZONES, findDepthZone, computeMovementVector } from './types';

export const WORLD_MIN_X = -5.5;
export const WORLD_MAX_X = 37.5;
export const LEDGE_START_X = 24.5;
export const LEDGE_TOP_Y = 1.65;
export const GRAVITY = 22.0;

export { DEPTH_ZONES, findDepthZone, computeMovementVector };

/**
 * Returns the solid floor surface height Y at world coordinate x.
 * The alley and courtyard sit at Y = 0; climbing the Stone Ledge at X >= 24.5
 * brings Chotu up to the Haveli Vista Terrace at Y = 1.65.
 */
export function groundHeightAt(x: number): number {
  if (x >= LEDGE_START_X) {
    return LEDGE_TOP_Y;
  }
  return 0;
}

/**
 * Clamps world Z to either the active 4-way courtyard bounds or returns 0
 * when Chotu is outside any 4-way depth zone (2-way alley guide).
 */
export function clampZForPosition(x: number, z: number): { targetZ: number; in4DZone: boolean } {
  const zone = findDepthZone(x);
  if (!zone) {
    return { targetZ: 0, in4DZone: false };
  }
  const clamped = Math.max(zone.minZ, Math.min(zone.maxZ, z));
  return { targetZ: clamped, in4DZone: true };
}

/**
 * Shortest angular difference in [-PI, PI] for smooth 3D character rotation.
 */
export function shortestAngleDelta(currentRad: number, targetRad: number): number {
  let diff = (targetRad - currentRad) % (Math.PI * 2);
  if (diff > Math.PI) diff -= Math.PI * 2;
  if (diff < -Math.PI) diff += Math.PI * 2;
  return diff;
}

/**
 * Determines whether Chotu can catch the Stone Ledge edge during a jump or demo trigger.
 */
export function canGrabStoneLedge(
  chotuX: number,
  chotuY: number,
  velY: number,
  chotuZ: number
): boolean {
  const nearEdgeX = chotuX >= LEDGE_START_X - 1.35 && chotuX <= LEDGE_START_X + 0.35;
  const nearEdgeY = chotuY >= 0.45 && chotuY <= LEDGE_TOP_Y - 0.12;
  const nearCenterZ = Math.abs(chotuZ) <= 1.5;
  return nearEdgeX && nearEdgeY && nearCenterZ && velY <= 5.5;
}

/**
 * Evaluates Chotu's stealth readout from posture, noise level, and dog state.
 */
export function evaluateStealthState(
  crouched: boolean,
  noiseLevel: number,
  dogState: string
): 'HIDDEN' | 'CROUCHED' | 'EXPOSED' | 'ALERTED' {
  if (dogState === 'STALKING' || dogState === 'BARKING') return 'ALERTED';
  if (noiseLevel >= 0.65) return 'EXPOSED';
  if (crouched) return 'CROUCHED';
  return 'HIDDEN';
}
