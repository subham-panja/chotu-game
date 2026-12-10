import { useState } from 'react';
import {
  BookOpen,
  Code2,
  Image as ImageIcon,
  Map,
  Menu,
  Sliders,
  X,
} from 'lucide-react';
import { ConceptGallery } from './components/ConceptGallery';
import { StageBlueprintView } from './components/StageBlueprintView';
import { GodotExplorer } from './components/GodotExplorer';
import { AudioVfxConsole } from './components/AudioVfxConsole';
import { DocsLibrary } from './components/DocsLibrary';
import catalogJson from './data/fullAssetCatalog.json';

type WorkspaceTab = 'concepts' | 'stages' | 'docs' | 'godot' | 'audio';

const GENERATED_PNG_COUNT = catalogJson.generatedCount;
const TOTAL_ASSET_COUNT = catalogJson.assets.length;
const DOCS_COUNT = catalogJson.docs.length;
const REPO_FILE_COUNT = 105 + GENERATED_PNG_COUNT;

const NAV_ITEMS: { id: WorkspaceTab; label: string; sub: string; icon: typeof ImageIcon }[] = [
  { id: 'concepts', label: 'Concept Assets', sub: `12 Folders · ${GENERATED_PNG_COUNT}/${TOTAL_ASSET_COUNT} PNGs`, icon: ImageIcon },
  { id: 'stages', label: 'Graybox Stages', sub: 'Stages 01–10 Blueprints', icon: Map },
  { id: 'docs', label: 'Design Docs', sub: `${DOCS_COUNT} Docs · GLB Mapper`, icon: BookOpen },
  { id: 'godot', label: 'Godot 4.7 Repo', sub: 'chotu-mobile & GLB Guide', icon: Code2 },
  { id: 'audio', label: 'Audio & Shaders', sub: 'Tension Director & 8-Bus SFX', icon: Sliders },
];

export default function App() {
  const [activeTab, setActiveTab] = useState<WorkspaceTab>('concepts');
  const [mobileNavOpen, setMobileNavOpen] = useState(false);

  const handleSelectTab = (tab: WorkspaceTab) => {
    setActiveTab(tab);
    setMobileNavOpen(false);
  };

  return (
    <div className="min-h-screen bg-[#090C12] text-[#EFEAE0]">
      {/* Mobile Header */}
      <header className="sticky top-0 z-30 flex items-center justify-between border-b border-white/10 bg-[#0D121C]/95 px-4 py-3 backdrop-blur lg:hidden">
        <div>
          <span className="font-display text-xl font-semibold tracking-wide text-[#EFEAE0]">
            CHOTU
          </span>
          <span className="ml-2 font-mono text-[11px] uppercase tracking-wider text-[#E2A43B]">
            Godot 4.7
          </span>
        </div>
        <button
          type="button"
          onClick={() => setMobileNavOpen((v) => !v)}
          aria-label="Toggle navigation menu"
          className="rounded border border-white/15 p-2 text-[#EFEAE0]"
        >
          {mobileNavOpen ? <X className="h-4 w-4" /> : <Menu className="h-4 w-4" />}
        </button>
      </header>

      <div className="flex min-h-screen">
        {/* Desktop Sidebar / Mobile Drawer */}
        <aside
          className={`fixed inset-y-0 left-0 z-40 flex w-64 flex-col border-r border-white/10 bg-[#0D121C] transition-transform duration-200 lg:sticky lg:top-0 lg:h-screen lg:shrink-0 lg:translate-x-0 ${
            mobileNavOpen ? 'translate-x-0' : '-translate-x-full'
          }`}
        >
          <div className="border-b border-white/10 px-5 py-6">
            <div className="font-mono text-[10px] uppercase tracking-[0.22em] text-[#E2A43B]">
              Old Delhi Monsoon · Act I
            </div>
            <h1 className="mt-1 font-display text-3xl font-semibold tracking-wide text-[#EFEAE0]">
              CHOTU
            </h1>
            <p className="mt-1 text-xs text-[#96A1B3]">
              Godot 4.7 Graybox &amp; Concept Studio
            </p>
          </div>

          <nav aria-label="Studio Sections" className="flex-1 space-y-1 p-3">
            {NAV_ITEMS.map((item) => {
              const Icon = item.icon;
              const isActive = activeTab === item.id;
              return (
                <button
                  key={item.id}
                  type="button"
                  onClick={() => handleSelectTab(item.id)}
                  className={`flex w-full items-start gap-3 rounded px-3 py-2.5 text-left transition-colors ${
                    isActive
                      ? 'bg-[#171E2C] text-[#EFEAE0]'
                      : 'text-[#96A1B3] hover:bg-white/[0.03] hover:text-[#EFEAE0]'
                  }`}
                >
                  <Icon
                    className={`mt-0.5 h-4 w-4 shrink-0 ${
                      isActive ? 'text-[#E2A43B]' : 'text-[#768399]'
                    }`}
                  />
                  <div className="min-w-0">
                    <div className="text-sm font-medium leading-tight">{item.label}</div>
                    <div className="mt-0.5 truncate text-[11px] text-[#7D8A9F]">{item.sub}</div>
                  </div>
                </button>
              );
            })}
          </nav>

          {/* Compact Build Summary */}
          <div className="border-t border-white/10 p-4 text-xs">
            <div className="font-mono text-[10px] uppercase tracking-wider text-[#96A1B3]">
              Local Repo Committed
            </div>
            <div className="mt-1.5 font-mono text-xs text-[#EFEAE0]">chotu-mobile (main)</div>
            <dl className="mt-3 grid grid-cols-2 gap-2 border-t border-white/10 pt-3 font-mono text-[11px] tabular-nums">
              <div>
                <dt className="text-[#7D8A9F]">Stages</dt>
                <dd className="text-[#EFEAE0]">10 + Gym</dd>
              </div>
              <div>
                <dt className="text-[#7D8A9F]">Docs</dt>
                <dd className="text-[#EFEAE0]">{DOCS_COUNT} + Guide</dd>
              </div>
              <div>
                <dt className="text-[#7D8A9F]">Folders</dt>
                <dd className="text-[#EFEAE0]">12 Stage</dd>
              </div>
              <div>
                <dt className="text-[#7D8A9F]">PNGs</dt>
                <dd className="text-[#34A39B]">
                  {GENERATED_PNG_COUNT} / {TOTAL_ASSET_COUNT}
                </dd>
              </div>
            </dl>
          </div>
        </aside>

        {/* Mobile Nav Backdrop */}
        {mobileNavOpen && (
          <div
            className="fixed inset-0 z-30 bg-black/60 lg:hidden"
            onClick={() => setMobileNavOpen(false)}
          />
        )}

        {/* Main Workspace Canvas */}
        <main className="min-w-0 flex-1">
          <div className="hidden items-center justify-between border-b border-white/10 bg-[#0B0F17]/90 px-8 py-3.5 lg:flex">
            <div className="flex items-center gap-6 font-mono text-xs text-[#96A1B3]">
              <span>
                Engine <strong className="font-medium text-[#EFEAE0]">Godot 4.7 Forward Mobile</strong>
              </span>
              <span>
                Physics <strong className="font-medium text-[#EFEAE0]">Jolt 3D</strong>
              </span>
              <span>
                Hero Canon <strong className="font-medium text-[#E2A43B]">Hands-Free Chotu</strong>
              </span>
            </div>
            <div className="font-mono text-xs tabular-nums text-[#34A39B]">
              {REPO_FILE_COUNT} Files · {DOCS_COUNT} Docs · 12 Stage Folders
            </div>
          </div>

          <div className="mx-auto max-w-7xl px-4 py-6 sm:px-6 lg:px-8 lg:py-8">
            {activeTab === 'concepts' && <ConceptGallery />}
            {activeTab === 'stages' && <StageBlueprintView />}
            {activeTab === 'docs' && <DocsLibrary />}
            {activeTab === 'godot' && <GodotExplorer />}
            {activeTab === 'audio' && <AudioVfxConsole />}
          </div>
        </main>
      </div>
    </div>
  );
}
