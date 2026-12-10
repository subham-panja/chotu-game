import { useEffect, useRef, useState } from 'react';
import {
  Check,
  Copy,
  Download,
  Eye,
  Folder,
  Layers,
  Search,
  Sparkles,
  Terminal,
  X,
} from 'lucide-react';
import catalogJson from '../data/fullAssetCatalog.json';
import {
  computeFolderStats,
  filterPromptCatalog,
  type PromptCatalogItem,
} from '../data/chotuLogic';

const ALL_ASSETS: PromptCatalogItem[] = catalogJson.assets as PromptCatalogItem[];
const ALL_FOLDERS: string[] = catalogJson.folders as string[];

const BATCH_GEN_CMD = `GEMINI_API_KEY="your-key" node chotu-mobile/scripts/generate_all_concept_assets.mjs`;

function ChromaKeyCanvas({
  src,
  alt,
  keyed,
  className = '',
}: {
  src: string;
  alt: string;
  keyed: boolean;
  className?: string;
}) {
  const canvasRef = useRef<HTMLCanvasElement | null>(null);
  const [loaded, setLoaded] = useState(false);

  useEffect(() => {
    if (!keyed) return;
    let active = true;
    const img = new Image();
    img.crossOrigin = 'anonymous';
    img.onload = () => {
      if (!active || !canvasRef.current) return;
      const canvas = canvasRef.current;
      const maxDim = 512;
      const scale = Math.min(1, maxDim / Math.max(img.width, img.height));
      canvas.width = Math.max(1, Math.round(img.width * scale));
      canvas.height = Math.max(1, Math.round(img.height * scale));
      const ctx = canvas.getContext('2d');
      if (!ctx) return;
      ctx.drawImage(img, 0, 0, canvas.width, canvas.height);
      const imgData = ctx.getImageData(0, 0, canvas.width, canvas.height);
      const data = imgData.data;
      for (let i = 0; i < data.length; i += 4) {
        const r = data[i];
        const g = data[i + 1];
        const b = data[i + 2];
        const greenDominance = g - Math.max(r, b);
        if (g > 110 && greenDominance > 42) {
          data[i + 3] = 0;
        } else if (g > 90 && greenDominance > 20) {
          data[i + 1] = Math.round(Math.max(r, b) + 12);
          data[i + 3] = Math.round(data[i + 3] * (1 - (greenDominance - 20) / 28));
        }
      }
      ctx.putImageData(imgData, 0, 0);
      setLoaded(true);
    };
    img.src = src;
    return () => {
      active = false;
    };
  }, [src, keyed]);

  if (!keyed) {
    return (
      <img
        src={src}
        alt={alt}
        referrerPolicy="no-referrer"
        className={`h-full w-full object-contain ${className}`}
        loading="lazy"
      />
    );
  }

  return (
    <div className="relative flex h-full w-full items-center justify-center bg-[radial-gradient(circle_at_50%_40%,#1B2435_0%,#0C1018_78%)]">
      <canvas
        ref={canvasRef}
        aria-label={`${alt} chroma-keyed preview`}
        className={`max-h-full max-w-full object-contain transition-opacity duration-200 ${
          loaded ? 'opacity-100' : 'opacity-0'
        } ${className}`}
      />
      {!loaded && (
        <img
          src={src}
          alt={alt}
          referrerPolicy="no-referrer"
          className="absolute inset-0 h-full w-full object-contain opacity-40"
        />
      )}
    </div>
  );
}

export function ConceptGallery() {
  const [chromaKeyPreview, setChromaKeyPreview] = useState(false);
  const [selectedFolder, setSelectedFolder] = useState<string | 'All'>('All');
  const [selectedAsset, setSelectedAsset] = useState<PromptCatalogItem | null>(null);
  const [query, setQuery] = useState('');
  const [statusFilter, setStatusFilter] = useState<'All' | PromptCatalogItem['status']>('All');
  const [copiedId, setCopiedId] = useState<string | null>(null);

  const folderStats = computeFolderStats(ALL_ASSETS, ALL_FOLDERS);
  const totalGenerated = ALL_ASSETS.filter((a) => a.status === 'Generated PNG').length;

  const visibleGenerated = ALL_ASSETS.filter(
    (a) =>
      a.status === 'Generated PNG' &&
      Boolean(a.publicUrl) &&
      (selectedFolder === 'All' || a.folder === selectedFolder),
  );

  const filteredCatalog = filterPromptCatalog(
    ALL_ASSETS,
    query,
    'All',
    'All',
    selectedFolder,
    statusFilter,
  );

  const handleCopy = async (id: string, text: string) => {
    try {
      await navigator.clipboard.writeText(text);
      setCopiedId(id);
      setTimeout(() => setCopiedId((prev) => (prev === id ? null : prev)), 1800);
    } catch {
      setCopiedId(null);
    }
  };

  return (
    <div className="space-y-8">
      {/* Header & View Mode Controls */}
      <div className="flex flex-col gap-4 border-b border-white/10 pb-6 md:flex-row md:items-end md:justify-between">
        <div>
          <p className="font-mono text-xs uppercase tracking-[0.18em] text-[#E2A43B]">
            Stage-Wise &amp; Folder-Wise Pipeline · {totalGenerated} / {ALL_ASSETS.length} PNGs Generated
          </p>
          <h2 className="mt-1 font-display text-3xl font-semibold tracking-tight text-[#EFEAE0] md:text-4xl">
            Concept Asset Folders
          </h2>
          <p className="mt-2 max-w-2xl text-sm text-[#96A1B3]">
            All <strong className="font-medium text-[#EFEAE0]">111 assets</strong> from{' '}
            <code className="text-[#EFEAE0]">asset_generation_pormpt_dont-delete.md</code> are organized stage-wise inside{' '}
            <code className="text-[#EFEAE0]">chotu-mobile/assets_concept/</code> with single-view{' '}
            <code className="text-[#34A39B]">#00FF00</code> prompts per folder.
          </p>
        </div>

        <div className="inline-flex shrink-0 flex-wrap items-center gap-1 rounded border border-white/10 bg-[#111621] p-1 sm:flex-nowrap">
          <button
            type="button"
            onClick={() => setChromaKeyPreview(false)}
            className={`inline-flex items-center gap-1.5 whitespace-nowrap rounded-[3px] px-3 py-1.5 text-xs font-medium transition-colors ${
              !chromaKeyPreview
                ? 'bg-[#E2A43B]/20 text-[#F0B955]'
                : 'text-[#96A1B3] hover:text-[#EFEAE0]'
            }`}
          >
            <Layers className="h-3.5 w-3.5" />
            Raw Green (#00FF00)
          </button>
          <button
            type="button"
            onClick={() => setChromaKeyPreview(true)}
            className={`inline-flex items-center gap-1.5 whitespace-nowrap rounded-[3px] px-3 py-1.5 text-xs font-medium transition-colors ${
              chromaKeyPreview
                ? 'bg-[#34A39B]/20 text-[#5BD1C8]'
                : 'text-[#96A1B3] hover:text-[#EFEAE0]'
            }`}
          >
            <Sparkles className="h-3.5 w-3.5" />
            Keyed Cutout
          </button>
        </div>
      </div>

      {/* Stage-Wise Folder Selector Rail */}
      <section aria-label="Asset Concept Folders">
        <div className="mb-3 flex items-center justify-between">
          <div className="flex items-center gap-2 font-mono text-xs uppercase tracking-wider text-[#96A1B3]">
            <Folder className="h-3.5 w-3.5 text-[#E2A43B]" />
            assets_concept/ Directory Tree (12 Folders)
          </div>
          <span className="font-mono text-xs tabular-nums text-[#96A1B3]">
            {selectedFolder === 'All'
              ? `Viewing All ${ALL_ASSETS.length} Assets`
              : `assets_concept/${selectedFolder}/`}
          </span>
        </div>

        <div className="grid grid-cols-2 gap-2 sm:grid-cols-4 lg:grid-cols-6 xl:grid-cols-7">
          <button
            type="button"
            onClick={() => setSelectedFolder('All')}
            className={`rounded border px-3 py-2 text-left transition-colors ${
              selectedFolder === 'All'
                ? 'border-[#E2A43B] bg-[#E2A43B]/15 text-[#EFEAE0]'
                : 'border-white/10 bg-[#111621] text-[#96A1B3] hover:border-white/20 hover:text-[#EFEAE0]'
            }`}
          >
            <div className="font-mono text-xs font-semibold">All Folders</div>
            <div className="mt-0.5 font-mono text-[11px] tabular-nums text-[#34A39B]">
              {totalGenerated}/{ALL_ASSETS.length} PNG
            </div>
          </button>

          {folderStats.map((fs) => {
            const active = selectedFolder === fs.folder;
            return (
              <button
                key={fs.folder}
                type="button"
                onClick={() => setSelectedFolder(fs.folder)}
                className={`rounded border px-3 py-2 text-left transition-colors ${
                  active
                    ? 'border-[#E2A43B] bg-[#E2A43B]/15 text-[#EFEAE0]'
                    : 'border-white/10 bg-[#111621] text-[#96A1B3] hover:border-white/20 hover:text-[#EFEAE0]'
                }`}
              >
                <div className="truncate font-mono text-xs font-medium">{fs.folder}/</div>
                <div
                  className={`mt-0.5 font-mono text-[11px] tabular-nums ${
                    fs.generated > 0 ? 'text-[#34A39B]' : 'text-[#7D8A9F]'
                  }`}
                >
                  {fs.generated}/{fs.total} PNG
                </div>
              </button>
            );
          })}
        </div>
      </section>

      {/* Generated PNG Gallery */}
      <section aria-label="Generated Green-Screen Concept PNGs">
        <div className="mb-4 flex items-center justify-between">
          <h3 className="text-sm font-semibold uppercase tracking-[0.12em] text-[#EFEAE0]">
            Generated PNGs in {selectedFolder === 'All' ? 'assets_concept/' : `assets_concept/${selectedFolder}/`} (
            {visibleGenerated.length})
          </h3>
          <span className="font-mono text-xs tabular-nums text-[#96A1B3]">
            Lossless PNG · Single Angle Only
          </span>
        </div>

        {visibleGenerated.length > 0 ? (
          <div className="grid grid-cols-1 gap-5 sm:grid-cols-2 lg:grid-cols-3 xl:grid-cols-4">
            {visibleGenerated.map((asset) => (
              <article
                key={asset.id}
                className="group flex flex-col overflow-hidden rounded-lg border border-white/10 bg-[#111621] transition-colors hover:border-white/20"
              >
                <div
                  className={`relative aspect-square w-full overflow-hidden border-b border-white/10 ${
                    chromaKeyPreview ? 'bg-[#0C1018]' : 'bg-[#00FF00]'
                  }`}
                >
                  <ChromaKeyCanvas
                    src={asset.publicUrl!}
                    alt={asset.title}
                    keyed={chromaKeyPreview}
                  />
                  <button
                    type="button"
                    onClick={() => setSelectedAsset(asset)}
                    aria-label={`Inspect ${asset.title}`}
                    className="absolute right-2.5 top-2.5 inline-flex items-center gap-1 rounded border border-white/15 bg-[#090C12]/85 px-2 py-1 text-[11px] font-medium text-[#EFEAE0] backdrop-blur-sm transition-colors hover:border-[#E2A43B] hover:text-[#F0B955]"
                  >
                    <Eye className="h-3 w-3" />
                    Inspect
                  </button>
                </div>

                <div className="flex flex-1 flex-col justify-between p-3.5">
                  <div>
                    <div className="flex items-center justify-between gap-2 font-mono text-[10px] uppercase tracking-wider">
                      <span className="text-[#E2A43B]">{asset.folder}/</span>
                      <span className="text-[#96A1B3]">{asset.viewAngle}</span>
                    </div>
                    <h4 className="mt-1 text-sm font-semibold text-[#EFEAE0]">{asset.title}</h4>
                    <p className="mt-1 line-clamp-2 text-xs text-[#96A1B3]">{asset.subtitle}</p>
                  </div>

                  <div className="mt-3 flex items-center justify-between gap-2 border-t border-white/10 pt-2.5">
                    <code className="truncate font-mono text-[10px] text-[#96A1B3]">
                      {asset.filename}
                    </code>
                    <a
                      href={asset.publicUrl!}
                      download={asset.filename}
                      className="inline-flex shrink-0 items-center gap-1 whitespace-nowrap rounded border border-white/15 bg-[#171E2C] px-2 py-1 text-[11px] font-medium text-[#EFEAE0] hover:border-[#E2A43B] hover:text-[#F0B955]"
                    >
                      <Download className="h-3 w-3" />
                      PNG
                    </a>
                  </div>
                </div>
              </article>
            ))}
          </div>
        ) : (
          <div className="rounded-lg border border-white/10 bg-[#111621] p-6 text-center">
            <p className="text-sm text-[#EFEAE0]">
              No PNGs generated yet inside <code className="font-mono text-[#E2A43B]">assets_concept/{selectedFolder}/</code>.
            </p>
            <p className="mt-1 text-xs text-[#96A1B3]">
              All 10 single-view <code className="font-mono">#00FF00</code> prompts for this stage are ready below and in{' '}
              <code className="font-mono text-[#EFEAE0]">assets_concept/{selectedFolder}/prompts.md</code> — ask for the next batch or run{' '}
              <code className="font-mono text-[#34A39B]">node scripts/generate_all_concept_assets.mjs --folder={selectedFolder}</code>.
            </p>
          </div>
        )}
      </section>

      {/* Batch Generator Strip */}
      <div className="rounded-lg border border-white/10 bg-[#111621] p-4 md:p-5">
        <div className="flex flex-col gap-3 md:flex-row md:items-center md:justify-between">
          <div className="flex items-start gap-2.5">
            <Terminal className="mt-0.5 h-4 w-4 shrink-0 text-[#34A39B]" />
            <div>
              <h3 className="text-xs font-semibold uppercase tracking-wider text-[#EFEAE0]">
                Auto-Generate Remaining {ALL_ASSETS.length - totalGenerated} PNGs Locally (Resumable)
              </h3>
              <p className="mt-0.5 text-xs text-[#96A1B3]">
                This chat session is rate-limited to 6 image generations per turn. Run the included script once locally to fill every remaining stage folder automatically (skips existing PNGs):
              </p>
            </div>
          </div>
          <button
            type="button"
            onClick={() => handleCopy('batch-cmd', BATCH_GEN_CMD)}
            className="inline-flex shrink-0 items-center gap-1.5 self-start whitespace-nowrap rounded border border-white/15 bg-[#171E2C] px-3 py-1.5 text-xs font-medium text-[#EFEAE0] hover:border-[#E2A43B] md:self-center"
          >
            {copiedId === 'batch-cmd' ? (
              <>
                <Check className="h-3.5 w-3.5 text-[#34A39B]" />
                Copied Command
              </>
            ) : (
              <>
                <Copy className="h-3.5 w-3.5" />
                Copy Batch Command
              </>
            )}
          </button>
        </div>
        <pre className="mt-3 overflow-x-auto rounded border border-white/10 bg-[#090C12] p-3 font-mono text-xs text-[#D6DEEB]">
          <code>{BATCH_GEN_CMD}</code>
        </pre>
      </div>

      {/* Full 111-Asset Stage-Wise Catalog Table */}
      <section className="rounded-lg border border-white/10 bg-[#111621] p-5 md:p-6">
        <div className="flex flex-col gap-4 border-b border-white/10 pb-5 lg:flex-row lg:items-center lg:justify-between">
          <div>
            <h3 className="text-base font-semibold text-[#EFEAE0]">
              Complete Asset Manifest ({filteredCatalog.length} / {ALL_ASSETS.length} Shown)
            </h3>
            <p className="mt-1 text-xs text-[#96A1B3]">
              Every character, enemy, and stage prop mapped to <code className="text-[#EFEAE0]">assets_concept/manifest.json</code>.
            </p>
          </div>

          <div className="flex flex-wrap items-center gap-2.5">
            <div className="relative">
              <Search className="pointer-events-none absolute left-3 top-1/2 h-3.5 w-3.5 -translate-y-1/2 text-[#96A1B3]" />
              <input
                type="text"
                value={query}
                onChange={(e) => setQuery(e.target.value)}
                placeholder="Search 111 assets..."
                aria-label="Search asset catalog"
                className="w-52 rounded border border-white/10 bg-[#090C12] py-1.5 pl-8 pr-3 text-xs text-[#EFEAE0] placeholder-[#68758A] focus:border-[#E2A43B] focus:outline-none"
              />
            </div>

            <select
              aria-label="Filter by status"
              value={statusFilter}
              onChange={(e) =>
                setStatusFilter(e.target.value as 'All' | PromptCatalogItem['status'])
              }
              className="rounded border border-white/10 bg-[#090C12] px-2.5 py-1.5 text-xs text-[#EFEAE0] focus:border-[#E2A43B] focus:outline-none"
            >
              <option value="All">All Statuses</option>
              <option value="Generated PNG">Generated PNG ({totalGenerated})</option>
              <option value="Prompt Ready">Prompt Ready ({ALL_ASSETS.length - totalGenerated})</option>
            </select>
          </div>
        </div>

        <div className="mt-4 max-h-[540px] overflow-auto">
          <table className="w-full min-w-[680px] border-collapse text-left text-xs">
            <thead className="sticky top-0 bg-[#111621]">
              <tr className="border-b border-white/10 font-mono text-[11px] uppercase tracking-wider text-[#96A1B3]">
                <th className="py-2.5 pr-4 font-medium">Asset &amp; Folder Path</th>
                <th className="px-3 py-2.5 font-medium">Folder</th>
                <th className="px-3 py-2.5 font-medium">Angle</th>
                <th className="px-3 py-2.5 font-medium">Status</th>
                <th className="py-2.5 pl-3 text-right font-medium">Action</th>
              </tr>
            </thead>
            <tbody className="divide-y divide-white/5">
              {filteredCatalog.map((item) => (
                <tr key={item.id} className="transition-colors hover:bg-white/[0.02]">
                  <td className="py-2.5 pr-4">
                    <div className="font-medium text-[#EFEAE0]">{item.title}</div>
                    <div className="mt-0.5 font-mono text-[11px] text-[#96A1B3]">
                      assets_concept/{item.relativePath}
                    </div>
                  </td>
                  <td className="whitespace-nowrap px-3 py-2.5 font-mono text-[#E2A43B]">
                    {item.folder}/
                  </td>
                  <td className="whitespace-nowrap px-3 py-2.5 text-[#96A1B3]">
                    {item.viewAngle}
                  </td>
                  <td className="whitespace-nowrap px-3 py-2.5 font-mono text-[11px]">
                    <span
                      className={
                        item.status === 'Generated PNG' ? 'text-[#34A39B]' : 'text-[#96A1B3]'
                      }
                    >
                      {item.status}
                    </span>
                  </td>
                  <td className="py-2.5 pl-3 text-right">
                    <button
                      type="button"
                      onClick={() => handleCopy(item.id, item.prompt)}
                      className="inline-flex items-center gap-1.5 whitespace-nowrap rounded border border-white/10 bg-[#171E2C] px-2.5 py-1 text-[11px] font-medium text-[#EFEAE0] hover:border-[#E2A43B] hover:text-[#F0B955]"
                    >
                      {copiedId === item.id ? (
                        <>
                          <Check className="h-3 w-3 text-[#34A39B]" />
                          Copied
                        </>
                      ) : (
                        <>
                          <Copy className="h-3 w-3" />
                          Copy Prompt
                        </>
                      )}
                    </button>
                  </td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>
      </section>

      {/* Lightbox Asset Inspector Modal */}
      {selectedAsset && selectedAsset.publicUrl && (
        <div
          role="dialog"
          aria-modal="true"
          aria-label={`Inspect ${selectedAsset.title}`}
          className="fixed inset-0 z-50 flex items-center justify-center bg-black/80 p-4 backdrop-blur-sm"
          onClick={() => setSelectedAsset(null)}
        >
          <div
            className="grid w-full max-w-4xl grid-cols-1 overflow-hidden rounded-lg border border-white/15 bg-[#111621] md:grid-cols-2"
            onClick={(e) => e.stopPropagation()}
          >
            <div
              className={`aspect-square w-full border-b border-white/10 md:border-b-0 md:border-r ${
                chromaKeyPreview ? 'bg-[#0C1018]' : 'bg-[#00FF00]'
              }`}
            >
              <ChromaKeyCanvas
                src={selectedAsset.publicUrl}
                alt={selectedAsset.title}
                keyed={chromaKeyPreview}
              />
            </div>

            <div className="flex flex-col justify-between p-6">
              <div>
                <div className="flex items-start justify-between gap-3">
                  <div>
                    <p className="font-mono text-xs uppercase tracking-wider text-[#E2A43B]">
                      {selectedAsset.folder}/ · {selectedAsset.viewAngle}
                    </p>
                    <h3 className="mt-1 font-display text-2xl font-semibold text-[#EFEAE0]">
                      {selectedAsset.title}
                    </h3>
                  </div>
                  <button
                    type="button"
                    onClick={() => setSelectedAsset(null)}
                    aria-label="Close inspector"
                    className="rounded border border-white/10 p-1.5 text-[#96A1B3] hover:border-white/25 hover:text-[#EFEAE0]"
                  >
                    <X className="h-4 w-4" />
                  </button>
                </div>

                <p className="mt-3 text-xs font-medium text-[#EFEAE0]">{selectedAsset.subtitle}</p>
                <p className="mt-2 max-h-40 overflow-y-auto rounded border border-white/10 bg-[#090C12] p-3 font-mono text-[11px] leading-relaxed text-[#96A1B3]">
                  {selectedAsset.prompt}
                </p>

                <dl className="mt-4 space-y-2 border-t border-white/10 pt-3.5 text-xs">
                  <div className="flex justify-between gap-3">
                    <dt className="text-[#96A1B3]">Repository PNG</dt>
                    <dd className="break-all font-mono text-[#EFEAE0]">{selectedAsset.repoPath}</dd>
                  </div>
                </dl>
              </div>

              <div className="mt-5 flex flex-wrap items-center gap-2.5 border-t border-white/10 pt-4">
                <button
                  type="button"
                  onClick={() => setChromaKeyPreview((v) => !v)}
                  className="rounded border border-white/15 bg-[#171E2C] px-3.5 py-2 text-xs font-medium text-[#EFEAE0] hover:border-[#34A39B]"
                >
                  {chromaKeyPreview ? 'Show Raw #00FF00' : 'Test Chroma-Key Cutout'}
                </button>
                <a
                  href={selectedAsset.publicUrl}
                  download={selectedAsset.filename}
                  className="inline-flex items-center gap-1.5 rounded bg-[#E2A43B] px-3.5 py-2 text-xs font-semibold text-[#090C12] hover:bg-[#F0B955]"
                >
                  <Download className="h-3.5 w-3.5" />
                  Download PNG
                </a>
              </div>
            </div>
          </div>
        </div>
      )}
    </div>
  );
}
