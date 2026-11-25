import { useEffect, useRef } from 'react';

export function AdminPendingDialog({ busy, mediaPending, onStay, onDiscard, onSave }: {
  busy: boolean;
  mediaPending: boolean;
  onStay: () => void;
  onDiscard: () => void;
  onSave: () => void;
}) {
  const dialog = useRef<HTMLDialogElement>(null);
  useEffect(() => {
    dialog.current?.showModal();
  }, []);

  return (
    <dialog
      ref={dialog}
      aria-labelledby="pending-heading"
      aria-describedby="pending-description"
      onCancel={(event) => { event.preventDefault(); if (!busy) onStay(); }}
      className="crystal-pending-dialog"
    >
      <h2 id="pending-heading" className="text-lg font-extrabold">Alterações não salvas</h2>
      <p id="pending-description" className="mt-2 text-sm text-slate-700">
        {mediaPending
          ? 'Há mídia pendente. Continue editando para concluir o envio ou descarte as alterações para sair.'
          : 'Salve suas alterações antes de sair ou descarte para continuar.'}
      </p>
      <div className="mt-5 flex flex-wrap gap-2">
        <button type="button" autoFocus disabled={busy} onClick={onStay} className="rounded-lg border px-3 py-2 text-sm font-semibold">Continuar editando</button>
        <button type="button" disabled={busy} onClick={onDiscard} className="rounded-lg border border-rose-200 px-3 py-2 text-sm font-semibold text-rose-800">Descartar alterações</button>
        {!mediaPending && <button type="button" disabled={busy} onClick={onSave} className="crystal-button">{busy ? 'Salvando…' : 'Salvar e continuar'}</button>}
      </div>
    </dialog>
  );
}
