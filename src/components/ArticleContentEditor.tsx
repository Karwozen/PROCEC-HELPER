import { Plus, Trash2 } from 'lucide-react';
import { contentBlocks, moveItem, sectionBlockId, type OrderedContent } from '../utils/contentOrder';
import { sectionTitles } from './ArticleContentSection';
import { SortableList } from './SortableList';

export function ArticleContentEditor({ value, onChange, disabled, fieldClass }: {
  value: OrderedContent;
  onChange: (content: OrderedContent) => void;
  disabled: boolean;
  fieldClass: string;
}) {
  const blocks = contentBlocks(value.secoes, value.passos, value.layout);
  const blockLabel = (block: typeof blocks[number]) => block.kind === 'steps' ? 'Passo a passo'
    : block.section.titulo?.trim() || sectionTitles[block.section.tipo] || 'Informações complementares';
  const addSection = () => {
    const ordem = Math.max(0, ...value.secoes.map(section => section.ordem)) + 1;
    onChange({ ...value, secoes: [...value.secoes, { ordem, tipo: 'OBSERVACOES', titulo: '', conteudo: '', iniciaRecolhida: true }], layout: [...value.layout, sectionBlockId(ordem)] });
  };
  const updateSection = (order: number, changes: Partial<OrderedContent['secoes'][number]>) => {
    onChange({ ...value, secoes: value.secoes.map(section => section.ordem === order ? { ...section, ...changes } : section) });
  };
  const updateStep = (order: number, changes: Partial<OrderedContent['passos'][number]>) => {
    onChange({ ...value, passos: value.passos.map(step => step.ordem === order ? { ...step, ...changes } : step) });
  };
  return <div className="space-y-6">
    <section className="rounded-2xl border border-blue-200 bg-blue-50/50 p-4" aria-labelledby="content-order-title">
      <div className="mb-3 flex flex-wrap items-center justify-between gap-3">
        <h3 id="content-order-title" className="font-extrabold">Organização do artigo</h3>
        <button type="button" disabled={disabled || value.secoes.length >= 30} onClick={addSection} className="inline-flex items-center gap-1 rounded-lg border border-blue-200 bg-white px-3 py-2 text-xs font-bold text-blue-800 disabled:opacity-40"><Plus size={15} aria-hidden="true" />Adicionar seção</button>
      </div>
      <p className="mb-4 text-xs leading-6 text-slate-600">De cima para baixo: esta será a sequência no portal. Arraste pela alça ou use as setas. Confira em Pré-visualizar e clique em Salvar tudo para guardar a ordem.</p>
      <SortableList label="Ordem dos blocos do artigo" disabled={disabled}
        items={blocks.map(block => ({ id: block.kind === 'steps' ? 'passos' : sectionBlockId(block.section.ordem), label: blockLabel(block) }))}
        onMove={(from, to) => onChange({ ...value, layout: moveItem(value.layout, from, to) })} />
    </section>
    {blocks.map(block => block.kind === 'section' ? <section key={sectionBlockId(block.section.ordem)} className="rounded-xl border border-slate-200 bg-slate-50 p-4">
      <div className="mb-3 flex items-center justify-between gap-3"><h3 className="font-extrabold">{blockLabel(block)}</h3>
        <button type="button" aria-label={`Remover seção ${blockLabel(block)}`} onClick={() => onChange({ ...value, secoes: value.secoes.filter(section => section.ordem !== block.section.ordem), layout: value.layout.filter(id => id !== sectionBlockId(block.section.ordem)) })} className="rounded-lg border border-rose-200 p-2 text-rose-700"><Trash2 size={16} aria-hidden="true" /></button>
      </div>
      <div className="grid gap-3 sm:grid-cols-2">
        <label className="text-xs font-bold text-slate-700">Tipo da seção<select value={block.section.tipo} onChange={event => updateSection(block.section.ordem, { tipo: event.target.value })} className={`${fieldClass} mt-1`}>{Object.entries(sectionTitles).map(([type, title]) => <option key={type} value={type}>{title}</option>)}</select></label>
        <label className="text-xs font-bold text-slate-700">Título da seção<input value={block.section.titulo ?? ''} maxLength={200} onChange={event => updateSection(block.section.ordem, { titulo: event.target.value || null })} placeholder="Título da seção" className={`${fieldClass} mt-1`} /></label>
      </div>
      <label className="mt-3 block text-xs font-bold text-slate-700">Conteúdo da seção<textarea value={block.section.conteudo} maxLength={4000} onChange={event => updateSection(block.section.ordem, { conteudo: event.target.value })} rows={4} placeholder="Use uma linha para cada item quando for uma lista." className={`${fieldClass} mt-1`} /></label>
      <label className="mt-2 flex items-center gap-2 text-xs"><input type="checkbox" checked={block.section.iniciaRecolhida} onChange={event => updateSection(block.section.ordem, { iniciaRecolhida: event.target.checked })} />Iniciar recolhida no portal</label>
    </section> : <section key="passos" aria-labelledby="steps-editor-title">
      <div className="mb-3 flex items-center justify-between gap-3"><h3 id="steps-editor-title" className="font-extrabold">Passo a passo</h3>
        <button type="button" disabled={disabled || value.passos.length >= 100} onClick={() => onChange({ ...value, passos: [...value.passos, { ordem: Math.max(0, ...value.passos.map(step => step.ordem)) + 1, titulo: `Passo ${value.passos.length + 1}`, instrucao: '', aviso: null }] })} className="inline-flex items-center gap-1 rounded-lg border border-blue-200 bg-blue-50 px-3 py-2 text-xs font-bold text-blue-800 disabled:opacity-40"><Plus size={15} aria-hidden="true" />Adicionar passo</button>
      </div>
      <p className="mb-3 text-xs leading-6 text-slate-500">Os passos também podem ser arrastados ou movidos pelas setas. Links vinculados acompanham o passo; se ele for removido, os links ficam no artigo.</p>
      <SortableList label="Ordem dos passos" disabled={disabled} onMove={(from, to) => onChange({ ...value, passos: moveItem(value.passos, from, to) })}
        items={value.passos.map((step, index) => ({ id: String(step.ordem), label: `Passo ${index + 1}`, content: <>
          <div className="flex items-end gap-3"><label className="min-w-0 flex-1 text-xs font-bold text-slate-700">Título do passo<input value={step.titulo} maxLength={200} onChange={event => updateStep(step.ordem, { titulo: event.target.value })} className={`${fieldClass} mt-1`} /></label>
            <button type="button" disabled={value.passos.length === 1} aria-label={`Remover passo ${index + 1}`} onClick={() => onChange({ ...value, passos: value.passos.filter(item => item.ordem !== step.ordem), links: value.links.map(link => link.passoOrdem === step.ordem ? { ...link, passoOrdem: null } : link) })} className="rounded-lg border border-rose-200 p-2 text-rose-700 disabled:opacity-30"><Trash2 size={16} aria-hidden="true" /></button>
          </div>
          <label className="mt-3 block text-xs font-bold text-slate-700">Instrução do passo<textarea value={step.instrucao} maxLength={4000} onChange={event => updateStep(step.ordem, { instrucao: event.target.value })} rows={3} className={`${fieldClass} mt-1`} /></label>
          <label className="mt-3 block text-xs font-bold text-slate-700">Aviso opcional<input value={step.aviso ?? ''} maxLength={1000} onChange={event => updateStep(step.ordem, { aviso: event.target.value || null })} className={`${fieldClass} mt-1`} /></label>
        </> }))} />
    </section>)}
  </div>;
}
