export type ChotuActionState =
  | 'IDLE'
  | 'WALK'
  | 'SPRINT'
  | 'CROUCH'
  | 'JUMP'
  | 'GRAB_IDLE'
  | 'GRAB_PUSH_WALK'
  | 'GRAB_PULL_WALK'
  | 'PICKUP_DOWN'
  | 'LIFT_UP'
  | 'HOLD_IDLE'
  | 'HOLD_WALK'
  | 'PUT_DOWN'
  | 'LEDGE_HANG'
  | 'LEDGE_PULL_UP'
  | 'LEDGE_SETTLE_DOWN';

export interface DepthZoneDef {
  id: string;
  label: string;
  minX: number;
  maxX: number;
  minZ: number;
  maxZ: number;
}

export interface HudSnapshot {
  zoneMode: '2-WAY' | '4-WAY';
  zoneLabel: string;
  actionState: ChotuActionState;
  interactPrompt: string | null;
  storyWhisper: string | null;
  stealthState: 'HIDDEN' | 'CROUCHED' | 'EXPOSED' | 'ALERTED';
  noiseLevel: number;
  dogState: string;
  chotuX: number;
  chotuZ: number;
  facingDeg: number;
  glbLoadedCount: number;
  glbTotalCount: number;
  audioEnabled: boolean;
  cameraMode: 'CINEMATIC' | 'CLOSE' | 'WIDE';
}

export const DEPTH_ZONES: DepthZoneDef[] = [
  {
    id: 'paan-courtyard',
    label: 'Paan & Auto-Rickshaw Courtyard',
    minX: 4.5,
    maxX: 21.5,
    minZ: -2.15,
    maxZ: 2.15,
  },
  {
    id: 'haveli-terrace',
    label: 'Haveli Vista Terrace',
    minX: 29.0,
    maxX: 38.0,
    minZ: -1.75,
    maxZ: 1.75,
  },
];

export function findDepthZone(x: number): DepthZoneDef | null {
  for (const z of DEPTH_ZONES) {
    if (x >= z.minX && x <= z.maxX) return z;
  }
  return null;
}

export function computeMovementVector(
  rawX: number,
  rawZ: number,
  in4DZone: boolean
): { dirX: number; dirZ: number; yawRad: number | null } {
  const mx = rawX;
  const mz = in4DZone ? rawZ : 0;
  const len = Math.hypot(mx, mz);
  if (len < 0.001) {
    return { dirX: 0, dirZ: 0, yawRad: null };
  }
  const dirX = mx / len;
  const dirZ = mz / len;
  // Standard Three.js +Z forward model rotated +PI/2 sits facing +X at yaw=0.
  // Aligning +X -> 0, -X -> PI, -Z (W / into alley) -> +PI/2, +Z (S / toward camera) -> -PI/2.
  const yawRad = Math.atan2(-dirZ, dirX);
  return { dirX, dirZ, yawRad };
}
