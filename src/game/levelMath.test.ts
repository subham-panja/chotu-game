import test from 'node:test';
import assert from 'node:assert/strict';
import {
  findDepthZone,
  computeMovementVector,
  groundHeightAt,
  clampZForPosition,
  shortestAngleDelta,
  canGrabStoneLedge,
  evaluateStealthState,
  LEDGE_START_X,
  LEDGE_TOP_Y,
} from './levelMath';

test('2-way alley restricts W/S depth movement while 4-way courtyard enables full 3D yaw', () => {
  assert.equal(findDepthZone(0.0), null);
  assert.equal(findDepthZone(23.2), null);

  const alleyMove = computeMovementVector(0, -1, false);
  assert.equal(alleyMove.dirX, 0);
  assert.equal(alleyMove.dirZ, 0);
  assert.equal(alleyMove.yawRad, null);

  const alleyDiag = computeMovementVector(1, -1, false);
  assert.equal(alleyDiag.dirX, 1);
  assert.equal(alleyDiag.dirZ, 0);
  assert.equal(alleyDiag.yawRad, 0);

  const courtyard = findDepthZone(12.0);
  assert.ok(courtyard !== null);
  assert.equal(courtyard.id, 'paan-courtyard');

  const moveIntoAlleyW = computeMovementVector(0, -1, true);
  assert.equal(moveIntoAlleyW.dirZ, -1);
  assert.ok(Math.abs((moveIntoAlleyW.yawRad ?? 0) - Math.PI / 2) < 1e-6);

  const moveTowardCamS = computeMovementVector(0, 1, true);
  assert.equal(moveTowardCamS.dirZ, 1);
  assert.ok(Math.abs((moveTowardCamS.yawRad ?? 0) - -Math.PI / 2) < 1e-6);

  const moveLeftA = computeMovementVector(-1, 0, true);
  assert.ok(Math.abs(Math.abs(moveLeftA.yawRad ?? 0) - Math.PI) < 1e-6);
});

test('ground height elevates cleanly onto the climbable Stone Ledge and Haveli Terrace', () => {
  assert.equal(groundHeightAt(0), 0);
  assert.equal(groundHeightAt(LEDGE_START_X - 0.1), 0);
  assert.equal(groundHeightAt(LEDGE_START_X), LEDGE_TOP_Y);
  assert.equal(groundHeightAt(33.0), LEDGE_TOP_Y);
});

test('Z clamping snaps smoothly back to lane outside depth zones and bounds inside courtyard', () => {
  const outside = clampZForPosition(2.0, 1.8);
  assert.equal(outside.in4DZone, false);
  assert.equal(outside.targetZ, 0);

  const inside = clampZForPosition(12.0, 9.0);
  assert.equal(inside.in4DZone, true);
  assert.equal(inside.targetZ, 2.15);
});

test('shortestAngleDelta wraps cleanly across +/- PI boundary', () => {
  const delta = shortestAngleDelta(Math.PI * 0.9, -Math.PI * 0.9);
  assert.ok(Math.abs(delta - Math.PI * 0.2) < 1e-5);
});

test('canGrabStoneLedge detects reachable mid-jump ledge catch', () => {
  assert.equal(canGrabStoneLedge(LEDGE_START_X - 0.6, 1.05, 1.0, 0), true);
  assert.equal(canGrabStoneLedge(10.0, 1.05, 1.0, 0), false);
  assert.equal(canGrabStoneLedge(LEDGE_START_X - 0.6, 0.1, 1.0, 0), false);
});

test('evaluateStealthState prioritizes dog alert and sprint noise over crouch', () => {
  assert.equal(evaluateStealthState(true, 0.1, 'STALKING'), 'ALERTED');
  assert.equal(evaluateStealthState(false, 0.85, 'SLEEPING'), 'EXPOSED');
  assert.equal(evaluateStealthState(true, 0.1, 'SLEEPING'), 'CROUCHED');
  assert.equal(evaluateStealthState(false, 0.2, 'SLEEPING'), 'HIDDEN');
});
