import * as THREE from 'three';

export interface MonsoonVfxHandle {
  update: (dt: number, elapsed: number, focusX: number, focusZ: number) => void;
  spawnFootRipple: (x: number, z: number, strength?: number) => void;
  triggerLightning: () => void;
  getLightningFlash: () => number;
  dispose: () => void;
}

const _dummy = new THREE.Object3D();

/**
 * Generates crisp procedural wet Old Delhi cobblestone CanvasTexture (albedo + roughness)
 * with SRGBColorSpace and anisotropic filtering.
 */
export function createWetCobbleTextures(maxAnisotropy: number): {
  map: THREE.CanvasTexture;
  roughnessMap: THREE.CanvasTexture;
} {
  const size = 512;
  const albedoCanvas = document.createElement('canvas');
  albedoCanvas.width = size;
  albedoCanvas.height = size;
  const ctx = albedoCanvas.getContext('2d')!;

  const roughCanvas = document.createElement('canvas');
  roughCanvas.width = size;
  roughCanvas.height = size;
  const rctx = roughCanvas.getContext('2d')!;

  ctx.fillStyle = '#0d1522';
  ctx.fillRect(0, 0, size, size);
  rctx.fillStyle = '#181818'; // glossy puddle seams
  rctx.fillRect(0, 0, size, size);

  const rows = 8;
  const cols = 6;
  const rowH = size / rows;
  const colW = size / cols;

  for (let r = 0; r < rows; r++) {
    const stagger = (r % 2) * (colW * 0.5);
    for (let c = -1; c <= cols; c++) {
      const x = c * colW + stagger + 4;
      const y = r * rowH + 4;
      const w = colW - 8;
      const h = rowH - 8;
      const shade = 26 + ((r * 17 + c * 29) & 15);
      const blueBoost = 12 + ((r * 7 + c * 11) & 11);
      ctx.fillStyle = `rgb(${shade}, ${shade + 6}, ${shade + blueBoost})`;
      ctx.beginPath();
      ctx.roundRect(x, y, w, h, 8);
      ctx.fill();

      const roughVal = 45 + ((r * 23 + c * 13) % 55);
      rctx.fillStyle = `rgb(${roughVal}, ${roughVal}, ${roughVal})`;
      rctx.beginPath();
      rctx.roundRect(x, y, w, h, 8);
      rctx.fill();
    }
  }

  const map = new THREE.CanvasTexture(albedoCanvas);
  map.colorSpace = THREE.SRGBColorSpace;
  map.wrapS = THREE.RepeatWrapping;
  map.wrapT = THREE.RepeatWrapping;
  map.repeat.set(16, 4);
  map.anisotropy = maxAnisotropy;

  const roughnessMap = new THREE.CanvasTexture(roughCanvas);
  roughnessMap.wrapS = THREE.RepeatWrapping;
  roughnessMap.wrapT = THREE.RepeatWrapping;
  roughnessMap.repeat.set(16, 4);
  roughnessMap.anisotropy = maxAnisotropy;

  return { map, roughnessMap };
}

export function createLakhoriBrickTexture(maxAnisotropy: number): THREE.CanvasTexture {
  const size = 512;
  const canvas = document.createElement('canvas');
  canvas.width = size;
  canvas.height = size;
  const ctx = canvas.getContext('2d')!;

  ctx.fillStyle = '#1b1414';
  ctx.fillRect(0, 0, size, size);

  const rows = 16;
  const cols = 6;
  const rowH = size / rows;
  const colW = size / cols;

  for (let r = 0; r < rows; r++) {
    const off = (r % 2) * (colW * 0.5);
    for (let c = -1; c <= cols; c++) {
      const x = c * colW + off + 3;
      const y = r * rowH + 3;
      const red = 62 + ((r * 19 + c * 31) % 34);
      const green = 34 + ((r * 11 + c * 17) % 18);
      const blue = 28 + ((r * 7 + c * 13) % 16);
      ctx.fillStyle = `rgb(${red}, ${green}, ${blue})`;
      ctx.fillRect(x, y, colW - 6, rowH - 5);
    }
  }

  // Monsoon damp streaks running vertically down masonry
  for (let s = 0; s < 18; s++) {
    const sx = (s * 43) % size;
    const grad = ctx.createLinearGradient(0, 0, 0, size);
    grad.addColorStop(0, 'rgba(8, 14, 24, 0.52)');
    grad.addColorStop(0.5, 'rgba(10, 18, 28, 0.14)');
    grad.addColorStop(1, 'rgba(8, 12, 18, 0.58)');
    ctx.fillStyle = grad;
    ctx.fillRect(sx, 0, 14 + (s % 16), size);
  }

  const tex = new THREE.CanvasTexture(canvas);
  tex.colorSpace = THREE.SRGBColorSpace;
  tex.wrapS = THREE.RepeatWrapping;
  tex.wrapT = THREE.RepeatWrapping;
  tex.repeat.set(12, 3);
  tex.anisotropy = maxAnisotropy;
  return tex;
}

/**
 * Volumetric additive light shaft cone ShaderMaterial (lanterns, Haveli window, searchlights).
 */
export function createVolumetricShaftMaterial(
  colorHex: number,
  intensity = 0.34
): THREE.ShaderMaterial {
  return new THREE.ShaderMaterial({
    transparent: true,
    depthWrite: false,
    blending: THREE.AdditiveBlending,
    side: THREE.DoubleSide,
    uniforms: {
      uColor: { value: new THREE.Color(colorHex) },
      uIntensity: { value: intensity },
      uTime: { value: 0 },
    },
    vertexShader: `
      varying vec2 vUv;
      varying vec3 vNormal;
      varying vec3 vViewDir;
      void main() {
        vUv = uv;
        vec4 mvPos = modelViewMatrix * vec4(position, 1.0);
        vNormal = normalize(normalMatrix * normal);
        vViewDir = normalize(-mvPos.xyz);
        gl_Position = projectionMatrix * mvPos;
      }
    `,
    fragmentShader: `
      uniform vec3 uColor;
      uniform float uIntensity;
      uniform float uTime;
      varying vec2 vUv;
      varying vec3 vNormal;
      varying vec3 vViewDir;
      void main() {
        float ndotv = abs(dot(normalize(vNormal), normalize(vViewDir)));
        float edgeFade = pow(ndotv, 1.85);
        float vertical = smoothstep(0.0, 0.25, vUv.y) * smoothstep(1.0, 0.08, vUv.y);
        float dust = 0.85 + 0.15 * sin(vUv.y * 28.0 - uTime * 2.2 + vUv.x * 16.0);
        float alpha = edgeFade * vertical * uIntensity * dust;
        gl_FragColor = vec4(uColor * (0.9 + 0.2 * dust), clamp(alpha, 0.0, 0.55));
      }
    `,
  });
}

/**
 * Drifting low-lying monsoon ground mist plane ShaderMaterial.
 */
export function createGroundMistMaterial(colorHex = 0x5c7da4, opacity = 0.22): THREE.ShaderMaterial {
  return new THREE.ShaderMaterial({
    transparent: true,
    depthWrite: false,
    side: THREE.DoubleSide,
    uniforms: {
      uColor: { value: new THREE.Color(colorHex) },
      uOpacity: { value: opacity },
      uTime: { value: 0 },
      uLightning: { value: 0 },
    },
    vertexShader: `
      varying vec2 vUv;
      void main() {
        vUv = uv;
        gl_Position = projectionMatrix * modelViewMatrix * vec4(position, 1.0);
      }
    `,
    fragmentShader: `
      uniform vec3 uColor;
      uniform float uOpacity;
      uniform float uTime;
      uniform float uLightning;
      varying vec2 vUv;
      float hash(vec2 p) {
        return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
      }
      float noise(vec2 p) {
        vec2 i = floor(p);
        vec2 f = fract(p);
        f = f * f * (3.0 - 2.0 * f);
        return mix(
          mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x),
          mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), f.x),
          f.y
        );
      }
      void main() {
        float n1 = noise(vUv * vec2(7.0, 3.0) + vec2(uTime * 0.14, uTime * 0.04));
        float n2 = noise(vUv * vec2(13.0, 6.0) - vec2(uTime * 0.09, 0.0));
        float mist = smoothstep(0.28, 0.85, n1 * 0.65 + n2 * 0.35);
        float edge = smoothstep(0.0, 0.22, vUv.x) * smoothstep(1.0, 0.78, vUv.x)
                   * smoothstep(0.0, 0.25, vUv.y) * smoothstep(1.0, 0.75, vUv.y);
        vec3 col = mix(uColor, vec3(0.84, 0.92, 1.0), uLightning * 0.55);
        gl_FragColor = vec4(col, mist * edge * (uOpacity + uLightning * 0.14));
      }
    `,
  });
}

export function setupMonsoonVfx(
  scene: THREE.Scene,
  moonlight: THREE.DirectionalLight,
  onThunder: () => void,
  volumetricMats: THREE.ShaderMaterial[],
  mistMats: THREE.ShaderMaterial[]
): MonsoonVfxHandle {
  // 1. Slanted 3D monsoon rain streaks via InstancedMesh
  const rainCount = 460;
  const rainGeo = new THREE.PlaneGeometry(0.018, 0.72);
  const rainMat = new THREE.MeshBasicMaterial({
    color: 0xa6c8ee,
    transparent: true,
    opacity: 0.44,
    depthWrite: false,
    side: THREE.DoubleSide,
  });
  const rainMesh = new THREE.InstancedMesh(rainGeo, rainMat, rainCount);
  rainMesh.frustumCulled = false;
  scene.add(rainMesh);

  const rainOffsets = new Float32Array(rainCount * 4); // x, y, z, speed
  for (let i = 0; i < rainCount; i++) {
    rainOffsets[i * 4 + 0] = (Math.random() - 0.5) * 28;
    rainOffsets[i * 4 + 1] = Math.random() * 11;
    rainOffsets[i * 4 + 2] = (Math.random() - 0.5) * 14;
    rainOffsets[i * 4 + 3] = 13 + Math.random() * 6;
  }

  // 2. Pooled expanding water ripple rings on wet cobbles
  interface Ripple {
    mesh: THREE.Mesh;
    mat: THREE.MeshBasicMaterial;
    age: number;
    maxAge: number;
    maxScale: number;
    active: boolean;
  }
  const ripples: Ripple[] = [];
  const rippleGeo = new THREE.RingGeometry(0.12, 0.17, 24);
  rippleGeo.rotateX(-Math.PI * 0.5);
  for (let i = 0; i < 24; i++) {
    const mat = new THREE.MeshBasicMaterial({
      color: 0xb7d9f8,
      transparent: true,
      opacity: 0,
      depthWrite: false,
    });
    const mesh = new THREE.Mesh(rippleGeo, mat);
    mesh.position.y = 0.025;
    mesh.visible = false;
    scene.add(mesh);
    ripples.push({ mesh, mat, age: 1, maxAge: 0.75, maxScale: 1.5, active: false });
  }
  let rippleCursor = 0;

  // 3. Electric meter box crackling sparks (positioned at x=12.5, y=2.1, z=-2.55)
  const sparkCount = 18;
  const sparkGeo = new THREE.BoxGeometry(0.04, 0.04, 0.04);
  const sparkMat = new THREE.MeshBasicMaterial({ color: 0x8be2ff });
  const sparkMesh = new THREE.InstancedMesh(sparkGeo, sparkMat, sparkCount);
  sparkMesh.frustumCulled = false;
  scene.add(sparkMesh);
  const sparkData = Array.from({ length: sparkCount }, () => ({
    x: 12.5,
    y: 2.15,
    z: -2.45,
    vx: 0,
    vy: 0,
    vz: 0,
    life: Math.random(),
  }));

  // 4. Lightning controller
  let lightningTimer = 7.5;
  let lightningFlash = 0;
  let rainRippleAcc = 0;
  const baseMoonIntensity = moonlight.intensity;

  const spawnFootRipple = (x: number, z: number, strength = 1.0) => {
    const r = ripples[rippleCursor % ripples.length];
    rippleCursor++;
    r.active = true;
    r.age = 0;
    r.maxAge = 0.65 + strength * 0.25;
    r.maxScale = 1.1 + strength * 1.4;
    r.mesh.position.set(x, 0.025, z);
    r.mesh.scale.setScalar(0.35);
    r.mesh.visible = true;
    r.mat.opacity = 0.65 * Math.min(strength, 1.2);
  };

  const triggerLightning = () => {
    lightningFlash = 1.0;
    lightningTimer = 11 + Math.random() * 8;
    onThunder();
  };

  const update = (dt: number, elapsed: number, focusX: number, focusZ: number) => {
    // Update rain streaks around player
    for (let i = 0; i < rainCount; i++) {
      let rx = rainOffsets[i * 4 + 0];
      let ry = rainOffsets[i * 4 + 1];
      const rz = rainOffsets[i * 4 + 2];
      const spd = rainOffsets[i * 4 + 3];
      ry -= spd * dt;
      rx -= spd * 0.16 * dt;
      if (ry < 0.05) {
        ry = 9.5 + Math.random() * 2.5;
        rx = (Math.random() - 0.5) * 28;
      }
      rainOffsets[i * 4 + 0] = rx;
      rainOffsets[i * 4 + 1] = ry;

      _dummy.position.set(focusX + rx, ry, focusZ + rz);
      _dummy.rotation.set(0, 0, -0.15);
      _dummy.scale.set(1, 0.8 + (i % 4) * 0.15, 1);
      _dummy.updateMatrix();
      rainMesh.setMatrixAt(i, _dummy.matrix);
    }
    rainMesh.instanceMatrix.needsUpdate = true;

    // Ambient raindrop puddle ripples
    rainRippleAcc += dt;
    if (rainRippleAcc >= 0.18) {
      rainRippleAcc = 0;
      spawnFootRipple(
        focusX + (Math.random() - 0.5) * 14,
        (Math.random() - 0.5) * 4.4,
        0.48
      );
    }

    // Animate ripple rings
    for (const r of ripples) {
      if (!r.active) continue;
      r.age += dt;
      const t = r.age / r.maxAge;
      if (t >= 1) {
        r.active = false;
        r.mesh.visible = false;
        continue;
      }
      const scale = 0.35 + t * r.maxScale;
      r.mesh.scale.setScalar(scale);
      r.mat.opacity = (1 - t) * (1 - t) * 0.62;
    }

    // Animate electric meter box sparks
    for (let i = 0; i < sparkCount; i++) {
      const s = sparkData[i];
      s.life -= dt * 1.9;
      if (s.life <= 0) {
        s.life = 0.25 + Math.random() * 0.55;
        s.x = 12.5 + (Math.random() - 0.5) * 0.22;
        s.y = 2.15 + (Math.random() - 0.5) * 0.18;
        s.z = -2.42;
        s.vx = (Math.random() - 0.5) * 2.4;
        s.vy = 0.6 + Math.random() * 1.8;
        s.vz = 1.2 + Math.random() * 2.2;
      } else {
        s.vy -= 9.2 * dt;
        s.x += s.vx * dt;
        s.y += s.vy * dt;
        s.z += s.vz * dt;
      }
      _dummy.position.set(s.x, Math.max(0.05, s.y), s.z);
      _dummy.rotation.set(elapsed * 6, i, 0);
      const sc = Math.max(0.01, s.life * 1.3);
      _dummy.scale.setScalar(sc);
      _dummy.updateMatrix();
      sparkMesh.setMatrixAt(i, _dummy.matrix);
    }
    sparkMesh.instanceMatrix.needsUpdate = true;

    // Periodic lightning storm flash
    lightningTimer -= dt;
    if (lightningTimer <= 0) {
      triggerLightning();
    }
    lightningFlash = Math.max(0, lightningFlash - dt * 2.4);
    const flicker = lightningFlash > 0.2 ? 0.65 + 0.35 * Math.sin(elapsed * 60) : lightningFlash;
    moonlight.intensity = baseMoonIntensity + flicker * 3.8;
    rainMat.opacity = 0.42 + flicker * 0.32;

    for (const vm of volumetricMats) {
      vm.uniforms.uTime.value = elapsed;
    }
    for (const mm of mistMats) {
      mm.uniforms.uTime.value = elapsed;
      mm.uniforms.uLightning.value = flicker;
    }
  };

  const dispose = () => {
    rainGeo.dispose();
    rainMat.dispose();
    rippleGeo.dispose();
    for (const r of ripples) r.mat.dispose();
    sparkGeo.dispose();
    sparkMat.dispose();
  };

  return {
    update,
    spawnFootRipple,
    triggerLightning,
    getLightningFlash: () => lightningFlash,
    dispose,
  };
}
