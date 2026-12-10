import { useState } from 'react';
import { Check, Code2, Copy, FolderGit2, Layers, Terminal } from 'lucide-react';
import { GODOT_SOURCE_PREVIEWS } from '../data/chotuData';
import catalogJson from '../data/fullAssetCatalog.json';

const REPO_FILE_COUNT = 105 + catalogJson.generatedCount;

const ANIMATION_CONTRACT = [
  { entity: 'Chotu (Hands-Free)', glb: 'chotu.glb', clips: 'idle, walk, sprint, crouch_idle, crawl, jump, fall, ledge_hoist, push, pull, climb, death' },
  { entity: 'Pariah Dog Stalker', glb: 'dog_stalker.glb', clips: 'sleep, idle_alert, walk_investigate, stalk, chase_run, lunge_bite' },
  { entity: 'Crow Sentry', glb: 'crow_sentry.glb', clips: 'perch_idle, alert_caw, swoop_dive' },
  { entity: 'Rat Swarm', glb: 'rat_swarm.glb', clips: 'scurry_loop, flee_scatter' },
  { entity: 'Giant Colossus / Sweeper', glb: 'giant_colossus.glb', clips: 'idle_sweep, alert_spot, slam_grab' },
];

const GIT_PUSH_SNIPPET = `git -C chotu-mobile remote add origin https://github.com/<your-username>/chotu-mobile.git
git -C chotu-mobile push -u origin main`;

export function GodotExplorer() {
  const [activeFileId, setActiveFileId] = useState(GODOT_SOURCE_PREVIEWS[0].id);
  const [copiedKey, setCopiedKey] = useState<string | null>(null);

  const activeFile =
    GODOT_SOURCE_PREVIEWS.find((f) => f.id === activeFileId) ?? GODOT_SOURCE_PREVIEWS[0];

  const handleCopy = async (key: string, text: string) => {
    try {
      await navigator.clipboard.writeText(text);
      setCopiedKey(key);
      setTimeout(() => setCopiedKey((prev) => (prev === key ? null : prev)), 1800);
    } catch {
      setCopiedKey(null);
    }
  };

  return (
    <div className="space-y-8">
      {/* Header */}
      <div className="border-b border-white/10 pb-6">
        <p className="font-mono text-xs uppercase tracking-[0.18em] text-[#E2A43B]">
          Godot 4.7+ Forward Mobile · Jolt Physics 3D · {REPO_FILE_COUNT} Committed Files
        </p>
        <h2 className="mt-1 font-display text-3xl font-semibold tracking-tight text-[#EFEAE0] md:text-4xl">
          Repository &amp; GLB Attachment Contract
        </h2>
        <p className="mt-2 max-w-2xl text-sm text-[#96A1B3]">
          The complete Godot 4.7 project is initialized and committed locally inside{' '}
          <code className="text-[#EFEAE0]">chotu-mobile/</code> on branch <code className="text-[#EFEAE0]">main</code>.
          Every actor prefab exposes a <code className="text-[#34A39B]">ModelMount</code> hook so your future{' '}
          <code className="text-[#EFEAE0]">.glb</code> models and skeletal animations drop straight in.
        </p>
      </div>

      {/* Git Push Banner */}
      <div className="rounded-lg border border-white/10 bg-[#111621] p-5">
        <div className="flex flex-col gap-3 md:flex-row md:items-center md:justify-between">
          <div className="flex items-start gap-3">
            <FolderGit2 className="mt-0.5 h-5 w-5 shrink-0 text-[#E2A43B]" />
            <div>
              <h3 className="text-sm font-semibold text-[#EFEAE0]">
                Push Local <code className="font-mono">chotu-mobile</code> Repo to GitHub
              </h3>
              <p className="mt-0.5 text-xs text-[#96A1B3]">
                GitHub CLI is not available in this sandbox container, so the repo is committed locally on{' '}
                <code className="font-mono text-[#EFEAE0]">main</code>. Create an empty{' '}
                <code className="font-mono text-[#EFEAE0]">chotu-mobile</code> repo on GitHub and run:
              </p>
            </div>
          </div>

          <button
            type="button"
            onClick={() => handleCopy('git-push', GIT_PUSH_SNIPPET)}
            className="inline-flex shrink-0 items-center gap-1.5 self-start whitespace-nowrap rounded border border-white/15 bg-[#171E2C] px-3 py-1.5 text-xs font-medium text-[#EFEAE0] hover:border-[#E2A43B] hover:text-[#F0B955] md:self-center"
          >
            {copiedKey === 'git-push' ? (
              <>
                <Check className="h-3.5 w-3.5 text-[#34A39B]" />
                Copied Commands
              </>
            ) : (
              <>
                <Copy className="h-3.5 w-3.5" />
                Copy Push Commands
              </>
            )}
          </button>
        </div>

        <pre className="mt-4 overflow-x-auto rounded border border-white/10 bg-[#090C12] p-3.5 font-mono text-xs text-[#D6DEEB]">
          <code>{GIT_PUSH_SNIPPET}</code>
        </pre>
      </div>

      {/* Code Browser */}
      <div className="grid grid-cols-1 gap-6 lg:grid-cols-12">
        <div className="space-y-2 lg:col-span-4">
          <div className="mb-2 flex items-center gap-2 font-mono text-xs uppercase tracking-wider text-[#96A1B3]">
            <Code2 className="h-3.5 w-3.5 text-[#E2A43B]" />
            Core Project Files
          </div>
          {GODOT_SOURCE_PREVIEWS.map((file) => {
            const active = file.id === activeFile.id;
            return (
              <button
                key={file.id}
                type="button"
                onClick={() => setActiveFileId(file.id)}
                className={`w-full rounded border p-3 text-left transition-colors ${
                  active
                    ? 'border-[#E2A43B] bg-[#171E2C]'
                    : 'border-white/10 bg-[#111621] hover:border-white/20'
                }`}
              >
                <div className="font-mono text-[11px] uppercase tracking-wider text-[#E2A43B]">
                  {file.category}
                </div>
                <div className="mt-1 truncate font-mono text-xs font-medium text-[#EFEAE0]">
                  {file.path.replace('chotu-mobile/', '')}
                </div>
                <p className="mt-1 line-clamp-2 text-[11px] text-[#96A1B3]">{file.summary}</p>
              </button>
            );
          })}
        </div>

        <div className="flex flex-col overflow-hidden rounded-lg border border-white/10 bg-[#111621] lg:col-span-8">
          <div className="flex flex-wrap items-center justify-between gap-2 border-b border-white/10 bg-[#151C29] px-4 py-3">
            <div className="flex items-center gap-2">
              <Terminal className="h-4 w-4 text-[#34A39B]" />
              <code className="font-mono text-xs text-[#EFEAE0]">{activeFile.path}</code>
            </div>
            <button
              type="button"
              onClick={() => handleCopy(activeFile.id, activeFile.code)}
              className="inline-flex items-center gap-1.5 rounded border border-white/10 bg-[#0D121B] px-2.5 py-1 text-xs text-[#EFEAE0] hover:border-[#E2A43B]"
            >
              {copiedKey === activeFile.id ? (
                <>
                  <Check className="h-3.5 w-3.5 text-[#34A39B]" />
                  Copied
                </>
              ) : (
                <>
                  <Copy className="h-3.5 w-3.5" />
                  Copy Snippet
                </>
              )}
            </button>
          </div>
          <p className="border-b border-white/5 px-4 py-2.5 text-xs text-[#96A1B3]">
            {activeFile.summary}
          </p>
          <pre className="flex-1 overflow-x-auto bg-[#090C12] p-4 font-mono text-xs leading-relaxed text-[#D6DEEB]">
            <code>{activeFile.code}</code>
          </pre>
        </div>
      </div>

      {/* GLB & AnimationPlayer Binding Table */}
      <div className="rounded-lg border border-white/10 bg-[#111621] p-5">
        <div className="mb-4 flex items-center gap-2">
          <Layers className="h-4 w-4 text-[#E2A43B]" />
          <h3 className="text-sm font-semibold text-[#EFEAE0]">
            Phase 2 GLB &amp; AnimationPlayer Slot Contract
          </h3>
        </div>
        <div className="overflow-x-auto">
          <table className="w-full min-w-[600px] border-collapse text-left text-xs">
            <thead>
              <tr className="border-b border-white/10 font-mono text-[11px] uppercase tracking-wider text-[#96A1B3]">
                <th className="py-2 pr-4 font-medium">Entity Prefab</th>
                <th className="px-3 py-2 font-medium">Target GLB Filename</th>
                <th className="py-2 pl-3 font-medium">Expected AnimationPlayer Clips</th>
              </tr>
            </thead>
            <tbody className="divide-y divide-white/5">
              {ANIMATION_CONTRACT.map((row) => (
                <tr key={row.glb}>
                  <td className="py-3 pr-4 font-medium text-[#EFEAE0]">{row.entity}</td>
                  <td className="whitespace-nowrap px-3 py-3 font-mono text-[#34A39B]">
                    {row.glb}
                  </td>
                  <td className="py-3 pl-3 font-mono text-[11px] text-[#96A1B3]">
                    {row.clips}
                  </td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>
      </div>
    </div>
  );
}
