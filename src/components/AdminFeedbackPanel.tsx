import { MessageSquare, RefreshCw } from 'lucide-react';
import type { ResumoEditorial } from '../api';

export function AdminFeedbackPanel({ data, loading, error, onRefresh, onArticle }: {
  data: ResumoEditorial | null;
  loading: boolean;
  error: string;
  onRefresh: () => void;
  onArticle: (id: number) => void;
}) {
  return (
    <section id="admin-feedback" aria-labelledby="feedback-heading" aria-busy={loading} className="crystal-panel mt-6 scroll-mt-5 p-4 sm:p-6">
      <div className="flex flex-wrap items-start justify-between gap-3">
        <div>
          <h2 id="feedback-heading" className="flex items-center gap-2 text-lg font-extrabold"><MessageSquare size={19} aria-hidden="true" /> Feedback das orientações</h2>
          <p className="mt-1 text-sm text-slate-600">Até 30 artigos, ordenados pela quantidade de respostas “Não resolveu”.</p>
        </div>
        <button type="button" disabled={loading} onClick={onRefresh} className="inline-flex items-center gap-2 rounded-lg border px-3 py-2 text-sm font-semibold">
          <RefreshCw size={16} aria-hidden="true" /> Atualizar feedback
        </button>
      </div>
      {error && <p role="alert" className="mt-4 text-sm text-rose-800">{error}</p>}
      {loading && !data && <p role="status" className="mt-4 text-sm">Carregando feedback…</p>}
      {data && (data.feedback.length ? (
        <div className="mt-4 overflow-x-auto">
          <table className="w-full min-w-[32rem] text-left text-sm">
            <caption className="sr-only">Respostas acumuladas por artigo</caption>
            <thead className="border-b text-slate-700">
              <tr>
                <th scope="col" className="py-2 pr-4">Artigo</th>
                <th scope="col" className="p-2 text-right">Resolveu</th>
                <th scope="col" className="p-2 text-right">Não resolveu</th>
                <th scope="col" className="p-2 text-right">Respostas</th>
              </tr>
            </thead>
            <tbody>
              {data.feedback.map((item) => (
                <tr key={item.artigoId} className="border-b border-slate-200 last:border-0">
                  <th scope="row" className="py-3 pr-4">
                    <button type="button" onClick={() => onArticle(item.artigoId)} className="text-left font-semibold text-blue-800 underline-offset-4 hover:underline">{item.titulo}</button>
                    <span className="block text-xs font-normal text-slate-600">{item.sistemaNome}</span>
                  </th>
                  <td className="p-2 text-right tabular-nums">{item.resolveu}</td>
                  <td className="p-2 text-right font-bold tabular-nums">{item.naoResolveu}</td>
                  <td className="p-2 text-right tabular-nums">{item.resolveu + item.naoResolveu}</td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>
      ) : <p className="mt-4 text-sm text-slate-700">Ainda não há respostas registradas.</p>)}
    </section>
  );
}
