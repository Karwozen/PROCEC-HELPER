import { ChevronDown } from 'lucide-react';

export const sectionTitles: Record<string, string> = {
  ANTES_DE_COMECAR: 'Antes de começar', SINTOMAS: 'Sintomas', CAUSAS: 'Possíveis causas',
  OBSERVACOES: 'Observações e atendimento', AVISO: 'Aviso', CONTEUDO: 'Informações complementares', OUTRO: 'Outras informações',
};

export interface ContentSection {
  tipo: string;
  titulo: string | null;
  conteudo: string;
  iniciaRecolhida: boolean;
}

export function ArticleContentSection({ section }: { section: ContentSection }) {
  const title = section.titulo?.trim() || sectionTitles[section.tipo] || 'Informações complementares';
  const lines = section.conteudo.split(/\r?\n/).map(line => line.trim()).filter(Boolean);
  return <details className="article-content-section group rounded-2xl border border-slate-200 bg-white" open={!section.iniciaRecolhida}>
    <summary className="flex cursor-pointer list-none items-center justify-between gap-4 rounded-2xl p-5 text-left hover:bg-blue-50/50">
      <h2 className="text-base font-extrabold text-slate-900">{title}</h2>
      <ChevronDown size={18} className="shrink-0 text-blue-700 transition-transform group-open:rotate-180" aria-hidden="true" />
    </summary>
    <div className="border-t border-slate-100 px-5 py-4 text-sm leading-7 text-slate-700">
      {['SINTOMAS', 'CAUSAS'].includes(section.tipo) && lines.length > 1
        ? <ul className="list-disc space-y-1 pl-5">{lines.map((line, index) => <li key={index}>{line}</li>)}</ul>
        : <p className="whitespace-pre-line">{section.conteudo || 'Seção sem conteúdo.'}</p>}
    </div>
  </details>;
}
