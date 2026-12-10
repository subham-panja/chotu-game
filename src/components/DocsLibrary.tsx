import { useEffect, useState } from 'react';
import { BookOpen, Download, FileText } from 'lucide-react';
import catalogJson from '../data/fullAssetCatalog.json';

interface DocEntry {
  filename: string;
  title: string;
  bytes: number;
  lines: number;
  repoPath: string;
  publicUrl: string;
}

const DOCS_LIST: DocEntry[] = catalogJson.docs as DocEntry[];

export function DocsLibrary() {
  const [selectedDoc, setSelectedDoc] = useState<DocEntry>(DOCS_LIST[0]);
  const [content, setContent] = useState<string>('');
  const [loading, setLoading] = useState<boolean>(false);

  useEffect(() => {
    let active = true;
    setLoading(true);
    fetch(selectedDoc.publicUrl)
      .then((res) => (res.ok ? res.text() : Promise.reject(new Error('Failed to load doc'))))
      .then((txt) => {
        if (active) {
          setContent(txt);
          setLoading(false);
        }
      })
      .catch(() => {
        if (active) {
          setContent('Unable to load document preview.');
          setLoading(false);
        }
      });
    return () => {
      active = false;
    };
  }, [selectedDoc]);

  return (
    <div className="space-y-8">
      <div className="border-b border-white/10 pb-6">
        <p className="font-mono text-xs uppercase tracking-[0.18em] text-[#E2A43B]">
          chotu-mobile/docs/ · GLB Asset Mapper + All 13 Design Specs Committed
        </p>
        <h2 className="mt-1 font-display text-3xl font-semibold tracking-tight text-[#EFEAE0] md:text-4xl">
          Project Design Documentation &amp; GLB Mapper
        </h2>
        <p className="mt-2 max-w-2xl text-sm text-[#96A1B3]">
          Includes the full 111-asset{' '}
          <code className="text-[#34A39B]">GLB_ASSET_MAPPER.md</code> (mapping every single-object
          concept PNG to its exact Godot 4.7 <code className="text-[#EFEAE0]">.glb</code> path and{' '}
          <code className="text-[#EFEAE0]">ModelMount</code> hook) plus all 13 attached specs inside{' '}
          <code className="text-[#EFEAE0]">chotu-mobile/docs/</code>.
        </p>
      </div>

      <div className="grid grid-cols-1 gap-6 lg:grid-cols-12">
        <div className="space-y-2 lg:col-span-4">
          <div className="mb-2 flex items-center gap-2 font-mono text-xs uppercase tracking-wider text-[#96A1B3]">
            <BookOpen className="h-3.5 w-3.5 text-[#E2A43B]" />
            Attached Design Docs ({DOCS_LIST.length})
          </div>
          <div className="max-h-[680px] space-y-1.5 overflow-y-auto pr-1">
            {DOCS_LIST.map((doc) => {
              const active = doc.filename === selectedDoc.filename;
              return (
                <button
                  key={doc.filename}
                  type="button"
                  onClick={() => setSelectedDoc(doc)}
                  className={`w-full rounded border p-3 text-left transition-colors ${
                    active
                      ? 'border-[#E2A43B] bg-[#171E2C]'
                      : 'border-white/10 bg-[#111621] hover:border-white/20'
                  }`}
                >
                  <div className="flex items-center justify-between gap-2 font-mono text-[11px]">
                    <span className="truncate text-[#E2A43B]">{doc.filename}</span>
                    <span className="shrink-0 tabular-nums text-[#7D8A9F]">
                      {doc.lines} ln
                    </span>
                  </div>
                  <div className="mt-1 line-clamp-1 text-xs font-medium text-[#EFEAE0]">
                    {doc.title}
                  </div>
                </button>
              );
            })}
          </div>
        </div>

        <div className="flex flex-col overflow-hidden rounded-lg border border-white/10 bg-[#111621] lg:col-span-8">
          <div className="flex flex-wrap items-center justify-between gap-2 border-b border-white/10 bg-[#151C29] px-4 py-3">
            <div className="flex min-w-0 items-center gap-2">
              <FileText className="h-4 w-4 shrink-0 text-[#34A39B]" />
              <code className="truncate font-mono text-xs text-[#EFEAE0]">
                {selectedDoc.repoPath}
              </code>
            </div>
            <div className="flex items-center gap-3">
              <span className="font-mono text-[11px] tabular-nums text-[#96A1B3]">
                {(selectedDoc.bytes / 1024).toFixed(1)} KB
              </span>
              <a
                href={selectedDoc.publicUrl}
                download={selectedDoc.filename}
                className="inline-flex items-center gap-1.5 whitespace-nowrap rounded border border-white/15 bg-[#0D121B] px-2.5 py-1 text-xs text-[#EFEAE0] hover:border-[#E2A43B]"
              >
                <Download className="h-3.5 w-3.5" />
                Download .md
              </a>
            </div>
          </div>

          <pre className="h-[640px] overflow-auto bg-[#090C12] p-5 font-mono text-xs leading-relaxed whitespace-pre-wrap text-[#D6DEEB]">
            {loading ? 'Loading document...' : content}
          </pre>
        </div>
      </div>
    </div>
  );
}
