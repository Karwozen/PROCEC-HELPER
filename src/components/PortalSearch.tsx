import { Search, X } from 'lucide-react';

interface PortalSearchProps {
  value: string;
  onChange: (value: string) => void;
  onSubmit?: () => void;
  label?: string;
}

export function PortalSearch({ value, onChange, onSubmit, label = 'Pesquisar na Central de Ajuda' }: PortalSearchProps) {
  return (
    <form role="search" aria-label={label} onSubmit={(event) => { event.preventDefault(); onSubmit?.(); }} className="portal-search crystal-panel flex items-center gap-2 rounded-2xl border border-slate-200 bg-white p-2 shadow-sm focus-within:border-blue-600 focus-within:ring-4 focus-within:ring-blue-100">
      <Search className="ml-2 h-5 w-5 shrink-0 text-blue-600 sm:ml-3" aria-hidden="true" />
      <input aria-label={label} type="search" value={value} onChange={(event) => onChange(event.target.value)} placeholder="Qual é a sua dúvida?" className="min-w-0 flex-1 bg-transparent px-1 py-3 text-base text-slate-900 outline-none placeholder:text-slate-500" />
      {value && <button type="button" onClick={() => onChange('')} aria-label="Limpar busca" className="rounded-lg p-2 text-slate-500 hover:bg-slate-100"><X className="h-4 w-4" aria-hidden="true" /></button>}
      {onSubmit && <button type="submit" className="crystal-button rounded-xl bg-blue-700 px-4 py-3 text-sm font-bold text-white transition-colors hover:bg-blue-800 sm:px-6">Buscar</button>}
    </form>
  );
}
