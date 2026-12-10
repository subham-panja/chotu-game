import { useState } from 'react';
import { Box, Compass, Flag, ShieldAlert, Volume2 } from 'lucide-react';
import { STAGE_BLUEPRINTS, type StageEntityNode } from '../data/chotuData';
import { worldToSchematicX } from '../data/chotuLogic';

const NODE_COLORS: Record<StageEntityNode['kind'], { fill: string; stroke: string; label: string }> = {
  crawlspace: { fill: 'rgba(52, 163, 155, 0.22)', stroke: '#34A39B', label: 'Stealth Cover' },
  enemy: { fill: 'rgba(217, 90, 78, 0.24)', stroke: '#D95A4E', label: 'Threat / AI' },
  hazard: { fill: 'rgba(226, 164, 59, 0.22)', stroke: '#E2A43B', label: 'Hazard / Trap' },
  checkpoint: { fill: 'rgba(138, 173, 244, 0.22)', stroke: '#8AADF4', label: 'Checkpoint' },
  interactable: { fill: 'rgba(198, 160, 246, 0.22)', stroke: '#C6A0F6', label: 'Puzzle / Raft' },
  climbable: { fill: 'rgba(166, 218, 149, 0.22)', stroke: '#A6DA95', label: 'Climbable' },
  exit: { fill: 'rgba(240, 185, 85, 0.30)', stroke: '#F0B955', label: 'Stage Exit' },
};

export function StageBlueprintView() {
  const [selectedStageId, setSelectedStageId] = useState<number>(1);
  const stage = STAGE_BLUEPRINTS.find((s) => s.id === selectedStageId) ?? STAGE_BLUEPRINTS[0];
  const [selectedNodeId, setSelectedNodeId] = useState<string>(stage.nodes[0].id);

  const activeNode =
    stage.nodes.find((n) => n.id === selectedNodeId) ?? stage.nodes[0];

  const handleStageSelect = (id: number) => {
    setSelectedStageId(id);
    const next = STAGE_BLUEPRINTS.find((s) => s.id === id);
    if (next && next.nodes.length > 0) {
      setSelectedNodeId(next.nodes[0].id);
    }
  };

  const viewWidth = 880;
  const viewHeight = 290;
  const floorBasePx = 225;
  const pxPerMeterY = 24;

  return (
    <div className="space-y-8">
      {/* Header */}
      <div className="border-b border-white/10 pb-6">
        <p className="font-mono text-xs uppercase tracking-[0.18em] text-[#E2A43B]">
          Act I Continuous World · X = 0.0m → 1200.0m
        </p>
        <h2 className="mt-1 font-display text-3xl font-semibold tracking-tight text-[#EFEAE0] md:text-4xl">
          Graybox Stage Blueprints (01–10)
        </h2>
        <p className="mt-2 max-w-2xl text-sm text-[#96A1B3]">
          Interactive 2.5D side-scrolling schematics mirrored directly from{' '}
          <code className="text-[#EFEAE0]">game/scripts/stage_runner.gd</code>. Select any stage and click a graybox
          block to inspect its coordinates and target <code className="text-[#EFEAE0]">.glb</code> mount slot.
        </p>
      </div>

      {/* 10-Stage Selector Rail */}
      <div className="grid grid-cols-2 gap-2 sm:grid-cols-5 lg:grid-cols-10">
        {STAGE_BLUEPRINTS.map((item) => {
          const isActive = item.id === stage.id;
          return (
            <button
              key={item.id}
              type="button"
              onClick={() => handleStageSelect(item.id)}
              className={`rounded border px-3 py-2.5 text-left transition-colors ${
                isActive
                  ? 'border-[#E2A43B] bg-[#E2A43B]/15 text-[#EFEAE0]'
                  : 'border-white/10 bg-[#111621] text-[#96A1B3] hover:border-white/20 hover:text-[#EFEAE0]'
              }`}
            >
              <div className="font-mono text-[11px] font-semibold tabular-nums text-[#E2A43B]">
                S{String(item.id).padStart(2, '0')}
              </div>
              <div className="mt-0.5 truncate text-xs font-medium">{item.title.replace(/^The /, '')}</div>
            </button>
          );
        })}
      </div>

      {/* Stage Details & Schematic Grid */}
      <div className="grid grid-cols-1 gap-6 xl:grid-cols-12">
        {/* Schematic Canvas */}
        <div className="rounded-lg border border-white/10 bg-[#111621] p-5 xl:col-span-8">
          <div className="flex flex-wrap items-baseline justify-between gap-2 border-b border-white/10 pb-4">
            <div>
              <span className="font-mono text-xs text-[#E2A43B]">{stage.code}</span>
              <h3 className="mt-0.5 font-display text-2xl font-semibold text-[#EFEAE0]">
                {stage.title}
              </h3>
            </div>
            <div className="font-mono text-xs tabular-nums text-[#96A1B3]">
              X: {stage.xMin}m → {stage.xMax}m · Base Y: {stage.baseY.toFixed(1)}m
            </div>
          </div>

          {/* Interactive SVG Blueprint */}
          <div className="mt-4 overflow-x-auto rounded border border-white/10 bg-[#0A0E15] p-3">
            <svg
              viewBox={`0 0 ${viewWidth} ${viewHeight}`}
              className="h-auto w-full min-w-[620px]"
              role="img"
              aria-label={`${stage.code} ${stage.title} graybox layout`}
            >
              {/* Subtle architectural grid lines */}
              {[0, 0.25, 0.5, 0.75, 1].map((t) => {
                const gx = 48 + t * (viewWidth - 96);
                const worldX = Math.round(stage.xMin + t * (stage.xMax - stage.xMin));
                return (
                  <g key={t}>
                    <line
                      x1={gx}
                      y1={20}
                      x2={gx}
                      y2={floorBasePx + 24}
                      stroke="rgba(255,255,255,0.06)"
                      strokeDasharray="3 4"
                    />
                    <text
                      x={gx}
                      y={floorBasePx + 42}
                      textAnchor="middle"
                      fill="#768399"
                      fontSize="10"
                      fontFamily="JetBrains Mono, monospace"
                    >
                      X={worldX}m
                    </text>
                  </g>
                );
              })}

              {/* Main walkway baseline */}
              <rect
                x={36}
                y={floorBasePx}
                width={viewWidth - 72}
                height={14}
                fill="#1D2534"
                stroke="rgba(255,255,255,0.14)"
              />

              {/* Stage Graybox Nodes */}
              {stage.nodes.map((node) => {
                const cx = worldToSchematicX(node.x, stage.xMin, stage.xMax, viewWidth, 56);
                const wPx = Math.max(
                  26,
                  Math.min(140, (node.width / (stage.xMax - stage.xMin)) * (viewWidth - 112)),
                );
                const hPx = Math.max(24, Math.min(130, node.height * pxPerMeterY));
                const relY = node.y - stage.baseY;
                const yPx = Math.max(24, floorBasePx - relY * pxPerMeterY - hPx);
                const palette = NODE_COLORS[node.kind];
                const isSelected = node.id === activeNode.id;

                return (
                  <g
                    key={node.id}
                    onClick={() => setSelectedNodeId(node.id)}
                    className="cursor-pointer"
                  >
                    <rect
                      x={cx - wPx / 2}
                      y={yPx}
                      width={wPx}
                      height={hPx}
                      rx={3}
                      fill={palette.fill}
                      stroke={isSelected ? '#EFEAE0' : palette.stroke}
                      strokeWidth={isSelected ? 2.2 : 1.3}
                    />
                    <circle cx={cx} cy={yPx + hPx / 2} r={3} fill={palette.stroke} />
                    <text
                      x={cx}
                      y={Math.max(16, yPx - 6)}
                      textAnchor="middle"
                      fill={isSelected ? '#EFEAE0' : '#96A1B3'}
                      fontSize="9.5"
                      fontFamily="JetBrains Mono, monospace"
                    >
                      {node.name.length > 18 ? `${node.name.slice(0, 17)}…` : node.name}
                    </text>
                  </g>
                );
              })}
            </svg>
          </div>

          {/* Legend */}
          <div className="mt-4 flex flex-wrap items-center gap-x-5 gap-y-2 text-xs text-[#96A1B3]">
            {Object.entries(NODE_COLORS).map(([kind, meta]) => (
              <div key={kind} className="inline-flex items-center gap-1.5">
                <span
                  className="inline-block h-2.5 w-2.5 rounded-[2px] border"
                  style={{ backgroundColor: meta.fill, borderColor: meta.stroke }}
                />
                <span>{meta.label}</span>
              </div>
            ))}
          </div>
        </div>

        {/* Selected Node & Stage Metadata Inspector */}
        <div className="flex flex-col gap-5 xl:col-span-4">
          <div className="rounded-lg border border-white/10 bg-[#111621] p-5">
            <div className="flex items-center justify-between gap-2">
              <span className="font-mono text-[11px] uppercase tracking-wider text-[#E2A43B]">
                Selected Graybox Node
              </span>
              <span className="font-mono text-[11px] text-[#96A1B3]">
                {NODE_COLORS[activeNode.kind].label}
              </span>
            </div>
            <h4 className="mt-1.5 text-lg font-semibold text-[#EFEAE0]">
              {activeNode.name}
            </h4>
            <p className="mt-2 text-xs leading-relaxed text-[#96A1B3]">
              {activeNode.detail}
            </p>

            <dl className="mt-4 space-y-2 border-t border-white/10 pt-3.5 text-xs">
              <div className="flex justify-between gap-2">
                <dt className="text-[#96A1B3]">World Position</dt>
                <dd className="font-mono tabular-nums text-[#EFEAE0]">
                  X={activeNode.x}m, Y={activeNode.y}m
                </dd>
              </div>
              <div className="flex justify-between gap-2">
                <dt className="text-[#96A1B3]">Graybox Footprint</dt>
                <dd className="font-mono tabular-nums text-[#EFEAE0]">
                  {activeNode.width}m × {activeNode.height}m
                </dd>
              </div>
              <div className="flex justify-between gap-2">
                <dt className="text-[#96A1B3]">GLB Mount Slot</dt>
                <dd className="font-mono text-[#34A39B]">{activeNode.glbSlot}</dd>
              </div>
            </dl>
          </div>

          <div className="rounded-lg border border-white/10 bg-[#111621] p-5 text-xs">
            <h4 className="font-mono text-[11px] uppercase tracking-wider text-[#96A1B3]">
              Stage Engineering Summary
            </h4>
            <div className="mt-3 space-y-3">
              <div className="flex items-start gap-2.5">
                <Compass className="mt-0.5 h-4 w-4 shrink-0 text-[#E2A43B]" />
                <div>
                  <div className="font-medium text-[#EFEAE0]">Primary Mechanic</div>
                  <p className="mt-0.5 text-[#96A1B3]">{stage.primaryMechanic}</p>
                </div>
              </div>
              <div className="flex items-start gap-2.5">
                <ShieldAlert className="mt-0.5 h-4 w-4 shrink-0 text-[#D95A4E]" />
                <div>
                  <div className="font-medium text-[#EFEAE0]">Active Threats</div>
                  <p className="mt-0.5 text-[#96A1B3]">{stage.threats.join(' · ')}</p>
                </div>
              </div>
              <div className="flex items-start gap-2.5">
                <Volume2 className="mt-0.5 h-4 w-4 shrink-0 text-[#34A39B]" />
                <div>
                  <div className="font-medium text-[#EFEAE0]">Key SFX Cues</div>
                  <p className="mt-0.5 font-mono text-[11px] text-[#96A1B3]">
                    {stage.sfxFocus.join(', ')}
                  </p>
                </div>
              </div>
              <div className="flex items-start gap-2.5">
                <Box className="mt-0.5 h-4 w-4 shrink-0 text-[#8AADF4]" />
                <div className="min-w-0">
                  <div className="font-medium text-[#EFEAE0]">Godot Scene Path</div>
                  <p className="mt-0.5 break-all font-mono text-[11px] text-[#96A1B3]">
                    {stage.scenePath}
                  </p>
                </div>
              </div>
            </div>
          </div>
        </div>
      </div>

      {/* Clickable Node Directory */}
      <div className="rounded-lg border border-white/10 bg-[#111621] p-5">
        <div className="mb-3 flex items-center gap-2 text-xs font-semibold uppercase tracking-wider text-[#EFEAE0]">
          <Flag className="h-3.5 w-3.5 text-[#E2A43B]" />
          Stage {String(stage.id).padStart(2, '0')} Interactive Entities ({stage.nodes.length})
        </div>
        <div className="grid grid-cols-1 gap-2.5 sm:grid-cols-2 lg:grid-cols-3">
          {stage.nodes.map((node) => {
            const active = node.id === activeNode.id;
            return (
              <button
                key={node.id}
                type="button"
                onClick={() => setSelectedNodeId(node.id)}
                className={`rounded border p-3 text-left transition-colors ${
                  active
                    ? 'border-[#E2A43B] bg-[#171E2C]'
                    : 'border-white/10 bg-[#0D121B] hover:border-white/20'
                }`}
              >
                <div className="flex items-center justify-between gap-2 font-mono text-[11px]">
                  <span style={{ color: NODE_COLORS[node.kind].stroke }}>
                    {NODE_COLORS[node.kind].label}
                  </span>
                  <span className="tabular-nums text-[#96A1B3]">X={node.x}m</span>
                </div>
                <div className="mt-1 text-xs font-semibold text-[#EFEAE0]">{node.name}</div>
                <div className="mt-0.5 truncate font-mono text-[11px] text-[#96A1B3]">
                  {node.glbSlot}
                </div>
              </button>
            );
          })}
        </div>
      </div>
    </div>
  );
}
