import * as THREE from 'three';
import type { ChotuActionState } from './types';

export interface ProceduralBoneRig {
  hips?: THREE.Bone;
  spine?: THREE.Bone;
  spine1?: THREE.Bone;
  spine2?: THREE.Bone;
  neck?: THREE.Bone;
  head?: THREE.Bone;
  leftShoulder?: THREE.Bone;
  leftArm?: THREE.Bone;
  leftForeArm?: THREE.Bone;
  leftHand?: THREE.Bone;
  rightShoulder?: THREE.Bone;
  rightArm?: THREE.Bone;
  rightForeArm?: THREE.Bone;
  rightHand?: THREE.Bone;
  leftUpLeg?: THREE.Bone;
  leftLeg?: THREE.Bone;
  rightUpLeg?: THREE.Bone;
  rightLeg?: THREE.Bone;
  fingers: THREE.Bone[];
}

export interface FallbackParts {
  root: THREE.Group;
  torso: THREE.Group;
  head: THREE.Group;
  leftArmPivot: THREE.Group;
  leftForeArmPivot: THREE.Group;
  rightArmPivot: THREE.Group;
  rightForeArmPivot: THREE.Group;
  leftLegPivot: THREE.Group;
  rightLegPivot: THREE.Group;
}

const _euler = new THREE.Euler();
const _deltaQ = new THREE.Quaternion();
const _targetQ = new THREE.Quaternion();

function matchBoneName(name: string, target: string): boolean {
  const n = name.toLowerCase().replace(/^mixamorig:?/, '');
  return n === target.toLowerCase();
}

export function extractBoneRig(root: THREE.Object3D): ProceduralBoneRig {
  const rig: ProceduralBoneRig = { fingers: [] };
  root.traverse((obj) => {
    if (!(obj instanceof THREE.Bone)) return;
    const n = obj.name;
    if (matchBoneName(n, 'hips')) rig.hips = obj;
    else if (matchBoneName(n, 'spine')) rig.spine = obj;
    else if (matchBoneName(n, 'spine1')) rig.spine1 = obj;
    else if (matchBoneName(n, 'spine2')) rig.spine2 = obj;
    else if (matchBoneName(n, 'neck')) rig.neck = obj;
    else if (matchBoneName(n, 'head')) rig.head = obj;
    else if (matchBoneName(n, 'leftshoulder')) rig.leftShoulder = obj;
    else if (matchBoneName(n, 'leftarm')) rig.leftArm = obj;
    else if (matchBoneName(n, 'leftforearm')) rig.leftForeArm = obj;
    else if (matchBoneName(n, 'lefthand')) rig.leftHand = obj;
    else if (matchBoneName(n, 'rightshoulder')) rig.rightShoulder = obj;
    else if (matchBoneName(n, 'rightarm')) rig.rightArm = obj;
    else if (matchBoneName(n, 'rightforearm')) rig.rightForeArm = obj;
    else if (matchBoneName(n, 'righthand')) rig.rightHand = obj;
    else if (matchBoneName(n, 'leftupleg')) rig.leftUpLeg = obj;
    else if (matchBoneName(n, 'leftleg')) rig.leftLeg = obj;
    else if (matchBoneName(n, 'rightupleg')) rig.rightUpLeg = obj;
    else if (matchBoneName(n, 'rightleg')) rig.rightLeg = obj;
    else if (/hand(thumb|index|middle|ring|pinky)/i.test(n)) {
      rig.fingers.push(obj);
    }
  });
  return rig;
}

function applyBoneOffset(
  bone: THREE.Bone | undefined,
  rx: number,
  ry: number,
  rz: number,
  weight: number
): void {
  if (!bone || weight <= 0.001) return;
  _euler.set(rx, ry, rz, 'XYZ');
  _deltaQ.setFromEuler(_euler);
  _targetQ.copy(bone.quaternion).multiply(_deltaQ);
  bone.quaternion.slerp(_targetQ, THREE.MathUtils.clamp(weight, 0, 1));
}

/**
 * Applies additive procedural skeletal poses on top of Chotu's embedded Mixamo animations
 * for Grab, Grab-Push/Pull Walk, Pick Up, Lift Up, Hold, Hold-Walk, Put Down,
 * Ledge Hang, Ledge Pull Body Up, and Settle Down.
 */
export function applyChotuProceduralPose(
  rig: ProceduralBoneRig | null,
  fallback: FallbackParts | null,
  state: ChotuActionState,
  statePhase: number,
  walkCycle: number,
  turnLeanRad: number,
  blendWeight: number
): void {
  const w = THREE.MathUtils.clamp(blendWeight, 0, 1);

  // Compute canonical joint angles (radians) for both real Mixamo skeleton and fallback rig
  let spinePitch = 0;
  let headPitch = 0;
  let leftArmPitch = 0;
  let rightArmPitch = 0;
  let leftArmInward = 0;
  let rightArmInward = 0;
  let elbowBend = 0;
  let fingerCurl = 0;
  let legLiftL = 0;
  let legLiftR = 0;
  let bodySinkY = 0;

  switch (state) {
    case 'GRAB_IDLE': {
      spinePitch = 0.24;
      leftArmPitch = -1.25;
      rightArmPitch = -1.25;
      leftArmInward = -0.22;
      rightArmInward = 0.22;
      elbowBend = 0.32;
      fingerCurl = 0.65;
      break;
    }
    case 'GRAB_PUSH_WALK': {
      const heave = Math.sin(walkCycle * 2.0) * 0.08;
      spinePitch = 0.36 + heave;
      leftArmPitch = -1.32 + heave * 0.5;
      rightArmPitch = -1.32 - heave * 0.5;
      leftArmInward = -0.20;
      rightArmInward = 0.20;
      elbowBend = 0.26;
      fingerCurl = 0.78;
      break;
    }
    case 'GRAB_PULL_WALK': {
      const tug = Math.sin(walkCycle * 2.0) * 0.09;
      spinePitch = -0.18 + tug;
      leftArmPitch = -1.15;
      rightArmPitch = -1.15;
      leftArmInward = -0.18;
      rightArmInward = 0.18;
      elbowBend = 0.72 + Math.abs(tug);
      fingerCurl = 0.85;
      break;
    }
    case 'PICKUP_DOWN': {
      const p = THREE.MathUtils.smoothstep(statePhase, 0, 1);
      spinePitch = 0.85 * p;
      headPitch = 0.28 * p;
      leftArmPitch = -0.65 * p;
      rightArmPitch = -0.65 * p;
      leftArmInward = -0.24 * p;
      rightArmInward = 0.24 * p;
      elbowBend = 0.35 * p;
      fingerCurl = 0.55 * p;
      bodySinkY = -0.22 * p;
      break;
    }
    case 'LIFT_UP': {
      const p = THREE.MathUtils.smoothstep(statePhase, 0, 1);
      spinePitch = THREE.MathUtils.lerp(0.85, -0.05, p);
      headPitch = THREE.MathUtils.lerp(0.28, -0.08, p);
      leftArmPitch = THREE.MathUtils.lerp(-0.65, -1.18, p);
      rightArmPitch = THREE.MathUtils.lerp(-0.65, -1.18, p);
      leftArmInward = -0.34;
      rightArmInward = 0.34;
      elbowBend = THREE.MathUtils.lerp(0.35, 1.05, p);
      fingerCurl = 0.85;
      bodySinkY = THREE.MathUtils.lerp(-0.22, 0.0, p);
      break;
    }
    case 'HOLD_IDLE': {
      const breath = Math.sin(walkCycle * 1.4) * 0.03;
      spinePitch = -0.04 + breath;
      leftArmPitch = -1.08 + breath;
      rightArmPitch = -1.08 + breath;
      leftArmInward = -0.34;
      rightArmInward = 0.34;
      elbowBend = 1.08;
      fingerCurl = 0.88;
      break;
    }
    case 'HOLD_WALK': {
      const bob = Math.sin(walkCycle * 2.0) * 0.06;
      spinePitch = 0.04 + bob * 0.5;
      leftArmPitch = -1.10 + bob;
      rightArmPitch = -1.10 - bob * 0.5;
      leftArmInward = -0.34;
      rightArmInward = 0.34;
      elbowBend = 1.04;
      fingerCurl = 0.90;
      break;
    }
    case 'PUT_DOWN': {
      const p = THREE.MathUtils.smoothstep(statePhase, 0, 1);
      spinePitch = THREE.MathUtils.lerp(0.0, 0.78, p);
      headPitch = 0.25 * p;
      leftArmPitch = THREE.MathUtils.lerp(-1.08, -0.58, p);
      rightArmPitch = THREE.MathUtils.lerp(-1.08, -0.58, p);
      leftArmInward = THREE.MathUtils.lerp(-0.34, -0.18, p);
      rightArmInward = THREE.MathUtils.lerp(0.34, 0.18, p);
      elbowBend = THREE.MathUtils.lerp(1.04, 0.32, p);
      fingerCurl = THREE.MathUtils.lerp(0.88, 0.15, p);
      bodySinkY = -0.20 * p;
      break;
    }
    case 'LEDGE_HANG': {
      const dangle = Math.sin(walkCycle * 2.2) * 0.12;
      spinePitch = -0.06;
      headPitch = -0.34;
      leftArmPitch = -2.75;
      rightArmPitch = -2.75;
      leftArmInward = 0.12;
      rightArmInward = -0.12;
      elbowBend = 0.28;
      fingerCurl = 0.95;
      legLiftL = 0.35 + dangle;
      legLiftR = 0.22 - dangle;
      break;
    }
    case 'LEDGE_PULL_UP': {
      const p = THREE.MathUtils.smoothstep(statePhase, 0, 1);
      spinePitch = THREE.MathUtils.lerp(-0.06, 0.48, p);
      headPitch = THREE.MathUtils.lerp(-0.32, 0.12, p);
      leftArmPitch = THREE.MathUtils.lerp(-2.75, -0.85, p);
      rightArmPitch = THREE.MathUtils.lerp(-2.75, -0.85, p);
      elbowBend = THREE.MathUtils.lerp(0.30, 1.15, Math.sin(p * Math.PI));
      fingerCurl = 0.90;
      legLiftL = 0.78 * p;
      legLiftR = 0.38 * p;
      break;
    }
    case 'LEDGE_SETTLE_DOWN': {
      const p = THREE.MathUtils.smoothstep(statePhase, 0, 1);
      const ease = 1 - p;
      spinePitch = 0.42 * ease;
      leftArmPitch = -0.68 * ease;
      rightArmPitch = -0.68 * ease;
      elbowBend = 0.55 * ease;
      bodySinkY = -0.14 * Math.sin(p * Math.PI);
      break;
    }
    default:
      break;
  }

  // 1. Apply to real Mixamo GLB skeleton bones
  if (rig) {
    applyBoneOffset(rig.spine, spinePitch * 0.45, 0, 0, w);
    applyBoneOffset(rig.spine1, spinePitch * 0.35, 0, 0, w);
    applyBoneOffset(rig.spine2, spinePitch * 0.25, 0, 0, w);
    applyBoneOffset(rig.head, headPitch, THREE.MathUtils.clamp(turnLeanRad * 0.55, -0.45, 0.45), 0, Math.max(w, 0.5));

    applyBoneOffset(rig.leftArm, leftArmPitch, leftArmInward, -0.42 * w, w);
    applyBoneOffset(rig.rightArm, rightArmPitch, rightArmInward, 0.42 * w, w);
    applyBoneOffset(rig.leftForeArm, 0, elbowBend, 0, w);
    applyBoneOffset(rig.rightForeArm, 0, -elbowBend, 0, w);

    if (legLiftL > 0.01) {
      applyBoneOffset(rig.leftUpLeg, -legLiftL, 0, 0, w);
      applyBoneOffset(rig.leftLeg, legLiftL * 0.85, 0, 0, w);
    }
    if (legLiftR > 0.01) {
      applyBoneOffset(rig.rightUpLeg, -legLiftR, 0, 0, w);
      applyBoneOffset(rig.rightLeg, legLiftR * 0.85, 0, 0, w);
    }
    if (fingerCurl > 0.02) {
      for (const f of rig.fingers) {
        applyBoneOffset(f, 0, 0, fingerCurl * 0.55, w);
      }
    }
  }

  // 2. Apply to composite procedural fallback Chotu (active instantly before GLB loads)
  if (fallback && fallback.root.visible) {
    const isMoving =
      state === 'WALK' ||
      state === 'SPRINT' ||
      state === 'CROUCH' ||
      state === 'GRAB_PUSH_WALK' ||
      state === 'GRAB_PULL_WALK' ||
      state === 'HOLD_WALK';
    const stride = isMoving ? Math.sin(walkCycle) * (state === 'SPRINT' ? 0.65 : 0.42) : 0;
    const crouchY = state === 'CROUCH' ? -0.18 : 0;
    fallback.torso.position.y = 0.52 + bodySinkY + crouchY + Math.abs(stride) * 0.03;
    fallback.torso.rotation.x = spinePitch + (state === 'CROUCH' ? 0.35 : state === 'SPRINT' ? 0.22 : 0);
    fallback.head.rotation.x = headPitch;
    fallback.head.rotation.y = THREE.MathUtils.clamp(turnLeanRad * 0.5, -0.45, 0.45);

    if (w > 0.05) {
      fallback.leftArmPivot.rotation.set(leftArmPitch, leftArmInward, 0.14);
      fallback.rightArmPivot.rotation.set(rightArmPitch, rightArmInward, -0.14);
      fallback.leftForeArmPivot.rotation.x = -elbowBend;
      fallback.rightForeArmPivot.rotation.x = -elbowBend;
    } else {
      fallback.leftArmPivot.rotation.set(stride * 0.85, 0, 0.12);
      fallback.rightArmPivot.rotation.set(-stride * 0.85, 0, -0.12);
      fallback.leftForeArmPivot.rotation.x = -0.25;
      fallback.rightForeArmPivot.rotation.x = -0.25;
    }
    fallback.leftLegPivot.rotation.x = legLiftL > 0.01 ? -legLiftL : -stride;
    fallback.rightLegPivot.rotation.x = legLiftR > 0.01 ? -legLiftR : stride;
  }
}

/**
 * Builds a rich multi-part composite procedural Old Delhi boy in yellow monsoon raincoat
 * (9 distinct anatomical/garment parts, bottom-center pivoted at y=0) so the scene is
 * immediately legible on frame 1 while chotu_front.glb streams in.
 */
export function buildFallbackChotu(): FallbackParts {
  const root = new THREE.Group();
  root.name = 'FallbackChotu';

  const coatMat = new THREE.MeshStandardMaterial({ color: 0xe2a82e, roughness: 0.42, metalness: 0.06 });
  const trimMat = new THREE.MeshStandardMaterial({ color: 0x9b6414, roughness: 0.72, metalness: 0.05 });
  const skinMat = new THREE.MeshStandardMaterial({ color: 0x8f5d3e, roughness: 0.65, metalness: 0.02 });
  const shortsMat = new THREE.MeshStandardMaterial({ color: 0x223044, roughness: 0.84, metalness: 0.02 });
  const bootMat = new THREE.MeshStandardMaterial({ color: 0x161920, roughness: 0.35, metalness: 0.12 });

  const torso = new THREE.Group();
  torso.position.set(0, 0.52, 0);
  root.add(torso);

  // Raincoat cone torso + hem flare + hood collar
  const coatBody = new THREE.Mesh(new THREE.CylinderGeometry(0.14, 0.22, 0.44, 12), coatMat);
  coatBody.position.y = 0.14;
  coatBody.castShadow = true;
  torso.add(coatBody);

  const collar = new THREE.Mesh(new THREE.TorusGeometry(0.135, 0.038, 8, 14), trimMat);
  collar.rotation.x = Math.PI * 0.5;
  collar.position.y = 0.35;
  torso.add(collar);

  // Head + raincoat hood cowl
  const head = new THREE.Group();
  head.position.set(0, 0.43, 0.02);
  torso.add(head);

  const face = new THREE.Mesh(new THREE.SphereGeometry(0.125, 14, 12), skinMat);
  head.add(face);

  const hood = new THREE.Mesh(
    new THREE.SphereGeometry(0.148, 14, 12, 0, Math.PI * 2, 0, Math.PI * 0.66),
    coatMat
  );
  hood.rotation.x = -0.35;
  hood.position.set(0, 0.02, -0.02);
  hood.castShadow = true;
  head.add(hood);

  // Eyes to clearly show 3D facing direction!
  const eyeMat = new THREE.MeshStandardMaterial({ color: 0x121010, roughness: 0.2 });
  for (const sx of [-0.044, 0.044]) {
    const eye = new THREE.Mesh(new THREE.SphereGeometry(0.018, 8, 8), eyeMat);
    eye.position.set(sx, 0.01, 0.115);
    head.add(eye);
  }

  // Arms + Forearms + Hands
  const makeArm = (sx: number) => {
    const pivot = new THREE.Group();
    pivot.position.set(sx * 0.18, 0.31, 0);
    const upper = new THREE.Mesh(new THREE.CapsuleGeometry(0.045, 0.16, 6, 8), coatMat);
    upper.position.y = -0.10;
    pivot.add(upper);

    const forePivot = new THREE.Group();
    forePivot.position.set(0, -0.20, 0);
    const lower = new THREE.Mesh(new THREE.CapsuleGeometry(0.038, 0.14, 6, 8), coatMat);
    lower.position.y = -0.08;
    forePivot.add(lower);
    const hand = new THREE.Mesh(new THREE.SphereGeometry(0.042, 8, 8), skinMat);
    hand.position.y = -0.17;
    forePivot.add(hand);

    pivot.add(forePivot);
    torso.add(pivot);
    return { pivot, forePivot };
  };
  const leftA = makeArm(1);
  const rightA = makeArm(-1);

  // Legs + Monsoon Boots
  const makeLeg = (sx: number) => {
    const pivot = new THREE.Group();
    pivot.position.set(sx * 0.085, 0.42, 0);
    const thigh = new THREE.Mesh(new THREE.CapsuleGeometry(0.052, 0.18, 6, 8), shortsMat);
    thigh.position.y = -0.12;
    pivot.add(thigh);
    const shin = new THREE.Mesh(new THREE.CylinderGeometry(0.044, 0.05, 0.18, 8), bootMat);
    shin.position.y = -0.30;
    pivot.add(shin);
    const foot = new THREE.Mesh(new THREE.BoxGeometry(0.095, 0.06, 0.16), bootMat);
    foot.position.set(0, -0.39, 0.03);
    pivot.add(foot);
    root.add(pivot);
    return pivot;
  };
  const leftLegPivot = makeLeg(1);
  const rightLegPivot = makeLeg(-1);

  return {
    root,
    torso,
    head,
    leftArmPivot: leftA.pivot,
    leftForeArmPivot: leftA.forePivot,
    rightArmPivot: rightA.pivot,
    rightForeArmPivot: rightA.forePivot,
    leftLegPivot,
    rightLegPivot,
  };
}
