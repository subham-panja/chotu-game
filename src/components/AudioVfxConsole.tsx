import { useState } from 'react';
import { CloudLightning, Sliders, Sparkles, Volume2, Zap } from 'lucide-react';
import { AUDIO_BUS_LAYOUT, SHADER_SPECS } from '../data/chotuData';
import { computeAdaptiveStemMix, computeTensionIndex } from '../data/chotuLogic';

export function AudioVfxConsole() {
  const [noise, setNoise] = useState(0.28);
  const [enemyProximity, setEnemyProximity] = useState(0.35);
  const [exposure, setExposure] = useState(0.2);
  const [pacingPressure, setPacingPressure] = useState(0.25);
  const [lightningFlash, setLightningFlash] = useState(false);
  const [thunderMask, setThunderMask] = useState(false);

  const tension = computeTensionIndex({
    noise,
    enemyProximity,
    exposure,
    pacingPressure,
    lightningFlashActive: lightningFlash,
    thunderMaskActive: thunderMask,
  });

  const mix = computeAdaptiveStemMix(tension);

  const stems = [
    { name: 'Stem 01 · Tanpura Drone', level: mix.tanpuraDrone, detail: 'Always-on subterranean nocturnal bed' },
    { name: 'Stem 02 · Bansuri / Sarangi', level: mix.bansuriSarangi, detail: 'Enters as enemies investigate (T > 0.18)' },
    { name: 'Stem 03 · Tabla / Dhol Pulse', level: mix.tablaPulse, detail: 'Drives stalking heartbeat rhythm (T > 0.42)' },
    { name: 'Stem 04 · Chase Percussion', level: mix.chasePercussion, detail: 'Full monsoon pursuit surge (T > 0.70)' },
  ];

  const regimeColor =
    mix.regime === 'Chase'
      ? 'text-[#D95A4E]'
      : mix.regime === 'Alert'
        ? 'text-[#E2A43B]'
        : mix.regime === 'Stalking'
          ? 'text-[#5BD1C8]'
          : 'text-[#8AADF4]';

  return (
    <div className="space-y-8">
      {/* Header */}
      <div className="border-b border-white/10 pb-6">
        <p className="font-mono text-xs uppercase tracking-[0.18em] text-[#E2A43B]">
          8-Bus Audio Hierarchy · 4-Stem Adaptive Score · 7 Production Shaders
        </p>
        <h2 className="mt-1 font-display text-3xl font-semibold tracking-tight text-[#EFEAE0] md:text-4xl">
          Audio Director &amp; VFX Console
        </h2>
        <p className="mt-2 max-w-2xl text-sm text-[#96A1B3]">
          Live simulation of <code className="text-[#EFEAE0]">GullyChaosDirector</code> using the exact formula{' '}
          <code className="text-[#E2A43B]">T = clamp(0.35·N + 0.25·E + 0.15·H + 0.25·P, 0, 1)</code> driving Godot’s
          adaptive music stems, camera FOV tightening, and fullscreen tension lens shader.
        </p>
      </div>

      {/* Interactive Tension Simulator */}
      <div className="grid grid-cols-1 gap-6 xl:grid-cols-12">
        <div className="rounded-lg border border-white/10 bg-[#111621] p-5 xl:col-span-6">
          <div className="flex flex-wrap items-center justify-between gap-2.5 border-b border-white/10 pb-3.5">
            <div className="flex items-center gap-2 whitespace-nowrap text-sm font-semibold text-[#EFEAE0]">
              <Sliders className="h-4 w-4 shrink-0 text-[#E2A43B]" />
              Chaos Director Inputs
            </div>
            <div className="flex flex-wrap items-center gap-2">
              <button
                type="button"
                onClick={() => setLightningFlash((v) => !v)}
                className={`inline-flex items-center gap-1.5 whitespace-nowrap rounded border px-2.5 py-1 text-xs font-medium transition-colors ${
                  lightningFlash
                    ? 'border-[#E2A43B] bg-[#E2A43B]/20 text-[#F0B955]'
                    : 'border-white/10 bg-[#0D121B] text-[#96A1B3] hover:text-[#EFEAE0]'
                }`}
              >
                <Zap className="h-3.5 w-3.5" />
                Lightning (+0.45 H)
              </button>
              <button
                type="button"
                onClick={() => setThunderMask((v) => !v)}
                className={`inline-flex items-center gap-1.5 whitespace-nowrap rounded border px-2.5 py-1 text-xs font-medium transition-colors ${
                  thunderMask
                    ? 'border-[#34A39B] bg-[#34A39B]/20 text-[#5BD1C8]'
                    : 'border-white/10 bg-[#0D121B] text-[#96A1B3] hover:text-[#EFEAE0]'
                }`}
              >
                <CloudLightning className="h-3.5 w-3.5" />
                Thunder Mask (-65% N)
              </button>
            </div>
          </div>

          <div className="mt-5 space-y-4">
            {[
              { id: 'noise', label: 'Noise Impulse (N · 35%)', value: noise, set: setNoise },
              { id: 'enemy', label: 'Enemy Proximity (E · 25%)', value: enemyProximity, set: setEnemyProximity },
              { id: 'exposure', label: 'Sightline / Light Exposure (H · 15%)', value: exposure, set: setExposure },
              { id: 'pacing', label: 'Stage Pacing Pressure (P · 25%)', value: pacingPressure, set: setPacingPressure },
            ].map((slider) => (
              <div key={slider.id}>
                <div className="mb-1.5 flex items-center justify-between text-xs">
                  <label htmlFor={`slider-${slider.id}`} className="font-medium text-[#EFEAE0]">
                    {slider.label}
                  </label>
                  <span className="font-mono tabular-nums text-[#E2A43B]">
                    {slider.value.toFixed(2)}
                  </span>
                </div>
                <input
                  id={`slider-${slider.id}`}
                  type="range"
                  min={0}
                  max={1}
                  step={0.01}
                  value={slider.value}
                  onChange={(e) => slider.set(Number(e.target.value))}
                  className="h-1.5 w-full cursor-pointer appearance-none rounded bg-[#1E2738] accent-[#E2A43B]"
                />
              </div>
            ))}
          </div>
        </div>

        {/* Live Telemetry & Adaptive Stems */}
        <div className="rounded-lg border border-white/10 bg-[#111621] p-5 xl:col-span-6">
          <div className="grid grid-cols-3 gap-3 border-b border-white/10 pb-4">
            <div>
              <div className="font-mono text-[11px] uppercase tracking-wider text-[#96A1B3]">
                Tension Index (T)
              </div>
              <div className="mt-1 font-mono text-2xl font-semibold tabular-nums text-[#EFEAE0]">
                {tension.toFixed(3)}
              </div>
              <div className={`mt-0.5 font-mono text-xs font-medium ${regimeColor}`}>
                {mix.regime} Regime
              </div>
            </div>
            <div>
              <div className="font-mono text-[11px] uppercase tracking-wider text-[#96A1B3]">
                2.5D Camera FOV
              </div>
              <div className="mt-1 font-mono text-2xl font-semibold tabular-nums text-[#EFEAE0]">
                {mix.fovDegrees.toFixed(1)}°
              </div>
              <div className="mt-0.5 text-xs text-[#96A1B3]">Base 46° → Tight 39°</div>
            </div>
            <div>
              <div className="font-mono text-[11px] uppercase tracking-wider text-[#96A1B3]">
                Lens Vignette
              </div>
              <div className="mt-1 font-mono text-2xl font-semibold tabular-nums text-[#EFEAE0]">
                {Math.round(mix.vignetteStrength * 100)}%
              </div>
              <div className="mt-0.5 text-xs text-[#96A1B3]">tension_lens.gdshader</div>
            </div>
          </div>

          <div className="mt-4 space-y-3.5">
            {stems.map((stem) => (
              <div key={stem.name}>
                <div className="flex items-center justify-between text-xs">
                  <span className="font-medium text-[#EFEAE0]">{stem.name}</span>
                  <span className="font-mono tabular-nums text-[#96A1B3]">
                    {Math.round(stem.level * 100)}%
                  </span>
                </div>
                <div className="mt-1.5 h-2 w-full overflow-hidden rounded bg-[#090C12]">
                  <div
                    className="h-full bg-[#E2A43B] transition-all duration-150"
                    style={{ width: `${Math.round(stem.level * 100)}%` }}
                  />
                </div>
                <p className="mt-1 text-[11px] text-[#7D8A9F]">{stem.detail}</p>
              </div>
            ))}
          </div>
        </div>
      </div>

      {/* 8-Bus Audio Hierarchy Table */}
      <div className="rounded-lg border border-white/10 bg-[#111621] p-5">
        <div className="mb-4 flex items-center gap-2">
          <Volume2 className="h-4 w-4 text-[#34A39B]" />
          <h3 className="text-sm font-semibold text-[#EFEAE0]">
            Godot 8-Bus Audio Layout (<code className="font-mono text-xs">default_bus_layout.tres</code>)
          </h3>
        </div>
        <div className="overflow-x-auto">
          <table className="w-full min-w-[660px] border-collapse text-left text-xs">
            <thead>
              <tr className="border-b border-white/10 font-mono text-[11px] uppercase tracking-wider text-[#96A1B3]">
                <th className="py-2 pr-4 font-medium">Bus Name</th>
                <th className="px-3 py-2 font-medium">Gain</th>
                <th className="px-3 py-2 font-medium">DSP Chain</th>
                <th className="py-2 pl-3 font-medium">Routing Role</th>
              </tr>
            </thead>
            <tbody className="divide-y divide-white/5">
              {AUDIO_BUS_LAYOUT.map((bus) => (
                <tr key={bus.name}>
                  <td className="whitespace-nowrap py-2.5 pr-4 font-mono font-medium text-[#EFEAE0]">
                    {bus.name}
                  </td>
                  <td className="whitespace-nowrap px-3 py-2.5 font-mono tabular-nums text-[#E2A43B]">
                    {bus.volumeDb}
                  </td>
                  <td className="px-3 py-2.5 text-[#34A39B]">{bus.effects}</td>
                  <td className="py-2.5 pl-3 text-[#96A1B3]">{bus.usage}</td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>
      </div>

      {/* 7 Production Shaders Grid */}
      <div className="rounded-lg border border-white/10 bg-[#111621] p-5">
        <div className="mb-4 flex items-center gap-2">
          <Sparkles className="h-4 w-4 text-[#E2A43B]" />
          <h3 className="text-sm font-semibold text-[#EFEAE0]">
            Included Mobile-Optimized Shaders ({SHADER_SPECS.length})
          </h3>
        </div>
        <div className="grid grid-cols-1 gap-3 md:grid-cols-2 lg:grid-cols-3">
          {SHADER_SPECS.map((sh) => (
            <div
              key={sh.filename}
              className="rounded border border-white/10 bg-[#0D121B] p-3.5"
            >
              <div className="flex items-center justify-between gap-2 font-mono text-[11px]">
                <span className="text-[#34A39B]">{sh.shaderType}</span>
                <span className="text-[#96A1B3]">{sh.target}</span>
              </div>
              <div className="mt-1 font-mono text-xs font-medium text-[#EFEAE0]">
                {sh.filename}
              </div>
              <p className="mt-1.5 text-xs leading-relaxed text-[#96A1B3]">{sh.summary}</p>
            </div>
          ))}
        </div>
      </div>
    </div>
  );
}
