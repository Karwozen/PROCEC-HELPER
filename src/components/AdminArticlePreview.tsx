import { useEffect, useRef } from 'react';
import { ExternalLink, Image as ImageIcon, X } from 'lucide-react';
import { AdminMidia, ArtigoStatus, LinkInput, PassoInput, SecaoInput } from '../api';
import { contentBlocks, type ContentBlockId } from '../utils/contentOrder';
import { ArticleContentSection } from './ArticleContentSection';

export interface AdminPreviewArticle {
  titulo: string;
  resumo: string;
  status: ArtigoStatus;
  secoes: SecaoInput[];
  passos: PassoInput[];
  links: LinkInput[];
  layout?: ContentBlockId[];
}

interface AdminArticlePreviewProps {
  artigo: AdminPreviewArticle;
  sistemaNome: string;
  categoriaNome: string;
  midias: AdminMidia[];
  mediaUrl: (midia: AdminMidia) => string | null;
  onClose: () => void;
}

export function AdminArticlePreview({
  artigo,
  sistemaNome,
  categoriaNome,
  midias,
  mediaUrl,
  onClose,
}: AdminArticlePreviewProps) {
  const dialogRef = useRef<HTMLDivElement>(null);
  useEffect(() => {
    const previousFocus = document.activeElement instanceof HTMLElement ? document.activeElement : null;
    const previousOverflow = document.body.style.overflow;
    const focusable = (): HTMLElement[] => {
      const dialog = dialogRef.current;
      if (!dialog) return [];
      return Array.from<HTMLElement>(dialog.querySelectorAll('button:not(:disabled), a[href], [tabindex="0"]'));
    };
    focusable()[0]?.focus();
    const closeOnEscape = (event: KeyboardEvent) => {
      if (event.key === 'Escape') onClose();
      if (event.key === 'Tab') {
        const items = focusable();
        const first = items[0], last = items[items.length - 1];
        if (event.shiftKey && document.activeElement === first) { event.preventDefault(); last?.focus(); }
        else if (!event.shiftKey && document.activeElement === last) { event.preventDefault(); first?.focus(); }
      }
    };
    document.addEventListener('keydown', closeOnEscape);
    document.body.style.overflow = 'hidden';
    return () => {
      document.removeEventListener('keydown', closeOnEscape);
      document.body.style.overflow = previousOverflow;
      previousFocus?.focus();
    };
  }, [onClose]);

  const activeMedia = midias.filter((item) => item.ativa).sort((a, b) => a.ordem - b.ordem);

  return (
    <div ref={dialogRef} className="crystal-preview fixed inset-0 z-50 overflow-y-auto bg-slate-950/70 p-3 sm:p-6" role="dialog" aria-modal="true" aria-labelledby="preview-title">
      <div className="mx-auto max-w-4xl overflow-hidden rounded-2xl bg-slate-50 shadow-2xl">
        <div className="sticky top-0 z-10 flex items-center justify-between gap-4 border-b bg-[#123B67] px-4 py-3 text-white sm:px-6">
          <div>
            <strong className="text-sm">Pré-visualização administrativa</strong>
            <p className="text-xs text-blue-200">Alterações ainda não publicadas podem aparecer nesta tela.</p>
          </div>
          <button type="button" onClick={onClose} className="rounded-lg p-2 hover:bg-white/10" aria-label="Fechar pré-visualização">
            <X className="h-5 w-5" />
          </button>
        </div>

        <article className="p-5 sm:p-8">
          <div className="mb-5 flex flex-wrap items-center gap-2 text-xs font-bold">
            <span className="rounded-full bg-blue-100 px-3 py-1 text-blue-900">{sistemaNome || 'Sistema não selecionado'}</span>
            <span className="rounded-full bg-slate-200 px-3 py-1 text-slate-700">{categoriaNome || 'Categoria não selecionada'}</span>
            <span className="rounded-full bg-amber-100 px-3 py-1 text-amber-900">{artigo.status.replace('_', ' ')}</span>
          </div>

          <h1 id="preview-title" className="text-2xl font-black text-slate-950 sm:text-4xl">
            {artigo.titulo.trim() || 'Artigo sem título'}
          </h1>
          <p className="mt-4 text-base leading-7 text-slate-700">
            {artigo.resumo.trim() || 'O resumo do artigo aparecerá aqui.'}
          </p>

          {contentBlocks(artigo.secoes, artigo.passos, artigo.layout).map(block => block.kind === 'section'
            ? <div key={`secao:${block.section.ordem}`} className="mt-7"><ArticleContentSection section={block.section} /></div>
            : <div key="passos"><section className="mt-8">
            <h2 className="text-xl font-black text-slate-950">Passo a passo</h2>
            <div className="mt-4 space-y-4">
              {artigo.passos.map((step, index) => (
                <div key={index} className="flex gap-4 rounded-2xl border border-slate-200 bg-white p-5">
                  <span className="flex h-9 w-9 shrink-0 items-center justify-center rounded-full bg-[#1769AA] text-sm font-black text-white">{index + 1}</span>
                  <div>
                    <h3 className="font-extrabold text-slate-900">{step.titulo.trim() || `Passo ${index + 1}`}</h3>
                    <p className="mt-1 whitespace-pre-line text-sm leading-6 text-slate-700">{step.instrucao.trim() || 'Instrução ainda não preenchida.'}</p>
                    {step.aviso?.trim() && <p className="mt-3 rounded-lg border border-amber-200 bg-amber-50 px-3 py-2 text-sm text-amber-950">{step.aviso}</p>}
                  </div>
                </div>
              ))}
            </div>
          </section></div>)}

          {activeMedia.length > 0 && (
            <section className="mt-8">
              <h2 className="text-xl font-black text-slate-950">Imagens e mídias</h2>
              <div className="mt-4 grid gap-4 sm:grid-cols-2">
                {activeMedia.map((media) => {
                  const url = mediaUrl(media);
                  return (
                    <figure key={media.midiaId} className="overflow-hidden rounded-2xl border border-slate-200 bg-white">
                      {media.tipo === 'IMAGEM' && url ? (
                        <img src={url} alt={media.textoAlternativo || media.legenda || 'Imagem do artigo'} className="max-h-80 w-full bg-slate-100 object-contain" />
                      ) : (
                        <div className="flex min-h-36 items-center justify-center bg-slate-100 text-slate-400"><ImageIcon className="h-8 w-8" /></div>
                      )}
                      <figcaption className="p-4 text-sm text-slate-700">
                        {media.legenda || media.textoAlternativo || 'Mídia sem legenda'}
                        {media.tipo !== 'IMAGEM' && url && <a href={url} target="_blank" rel="noreferrer" className="mt-2 flex items-center gap-1 font-bold text-[#1769AA]">Abrir mídia <ExternalLink className="h-3.5 w-3.5" /></a>}
                      </figcaption>
                    </figure>
                  );
                })}
              </div>
            </section>
          )}

          {artigo.links.length > 0 && (
            <section className="mt-8 rounded-2xl border border-blue-200 bg-blue-50 p-5">
              <h2 className="font-extrabold text-slate-950">Links oficiais</h2>
              <ul className="mt-3 space-y-2">
                {artigo.links.map((link, index) => (
                  <li key={index}><a href={link.url} target="_blank" rel="noreferrer" className="inline-flex items-center gap-1 break-all text-sm font-bold text-[#1769AA]">{link.titulo || link.url}<ExternalLink className="h-3.5 w-3.5 shrink-0" /></a></li>
                ))}
              </ul>
            </section>
          )}
        </article>
      </div>
    </div>
  );
}
