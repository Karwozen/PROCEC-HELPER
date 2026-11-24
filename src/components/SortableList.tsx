import { useRef, useState, type ReactNode } from 'react';
import { ArrowDown, ArrowUp, GripVertical } from 'lucide-react';

interface SortableItem { id: string; label: string; content?: ReactNode }

/** Drag handles leave text fields selectable. Arrow buttons also work on touch
 * screens and keyboards; the DOM order always matches the reading order. */
export function SortableList({ items, onMove, disabled = false, label }: {
  items: SortableItem[];
  onMove: (from: number, to: number) => void;
  disabled?: boolean;
  label: string;
}) {
  const [dragId, setDragId] = useState<string | null>(null);
  const [overId, setOverId] = useState<string | null>(null);
  const [announcement, setAnnouncement] = useState('');
  const listRef = useRef<HTMLOListElement>(null);
  const drag = useRef<{ id: string; startY: number; active: boolean; targetId: string | null } | null>(null);
  const cancelDrag = () => { drag.current = null; setDragId(null); setOverId(null); };
  const move = (from: number, to: number) => {
    if (disabled || from < 0 || to < 0 || to >= items.length || from === to) return;
    onMove(from, to);
    setAnnouncement(`${items[from].label}: posição ${to + 1} de ${items.length}.`);
  };
  return <>
    <ol ref={listRef} aria-label={label} className="content-sort-list">
      {items.map((item, index) => <li key={item.id} data-content-sort-id={item.id}
        className={`content-sort-item ${dragId === item.id ? 'is-dragging' : ''} ${overId === item.id ? 'is-drop-target' : ''}`}>
        <div className="content-sort-toolbar">
          <button type="button" disabled={disabled || items.length < 2}
            className="content-drag-handle" aria-label={`Arrastar ${item.label}`} title="Arraste para reorganizar ou use as setas"
            onPointerDown={event => {
              if (disabled || event.button !== 0) return;
              event.preventDefault(); event.currentTarget.focus();
              event.currentTarget.setPointerCapture(event.pointerId);
              drag.current = { id: item.id, startY: event.clientY, active: false, targetId: null };
            }}
            onPointerMove={event => {
              const current = drag.current;
              if (disabled || !current || Math.abs(event.clientY - current.startY) < 5 && !current.active) return;
              current.active = true; setDragId(current.id);
              const target = document.elementFromPoint(event.clientX, event.clientY)?.closest<HTMLElement>('[data-content-sort-id]');
              current.targetId = target?.closest('ol') === listRef.current ? target.dataset.contentSortId ?? null : null;
              setOverId(current.targetId === current.id ? null : current.targetId);
            }}
            onPointerUp={event => {
              const current = drag.current;
              if (current?.active && current.targetId) move(items.findIndex(candidate => candidate.id === current.id), items.findIndex(candidate => candidate.id === current.targetId));
              cancelDrag();
              if (event.currentTarget.hasPointerCapture(event.pointerId)) event.currentTarget.releasePointerCapture(event.pointerId);
            }} onPointerCancel={cancelDrag} onLostPointerCapture={cancelDrag}
            onKeyDown={event => { if (event.key === 'Escape') cancelDrag(); }}>
            <GripVertical size={18} aria-hidden="true" />
          </button>
          <span className="content-sort-position" aria-hidden="true">{index + 1}</span>
          <strong>{item.label}</strong>
          <div className="content-sort-actions">
            <button type="button" disabled={disabled || index === 0} aria-label={`Subir ${item.label}`} onClick={() => move(index, index - 1)}><ArrowUp size={16} aria-hidden="true" /></button>
            <button type="button" disabled={disabled || index === items.length - 1} aria-label={`Descer ${item.label}`} onClick={() => move(index, index + 1)}><ArrowDown size={16} aria-hidden="true" /></button>
          </div>
        </div>
        {item.content && <div className="content-sort-fields">{item.content}</div>}
      </li>)}
    </ol>
    <p role="status" className="sr-only">{announcement}</p>
  </>;
}
