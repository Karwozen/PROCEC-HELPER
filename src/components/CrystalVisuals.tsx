import { useId } from 'react';

/** Decorative vector ribbons; kept separate from readable content. */
export function CrystalRibbons({ className = '' }: { className?: string }) {
  const id = useId().replace(/:/g, '');
  return (
    <svg className={`crystal-ribbons ${className}`} viewBox="0 0 640 620" fill="none" aria-hidden="true" focusable="false">
      <defs>
        <linearGradient id={`${id}-glass`} x1="60" y1="30" x2="530" y2="580" gradientUnits="userSpaceOnUse">
          <stop stopColor="#eefbff" stopOpacity=".9" /><stop offset=".2" stopColor="#6bd4ff" stopOpacity=".45" /><stop offset=".48" stopColor="#b8dcff" stopOpacity=".18" /><stop offset=".7" stopColor="#dceeff" stopOpacity=".8" /><stop offset="1" stopColor="#75c9ff" stopOpacity=".25" />
        </linearGradient>
        <linearGradient id={`${id}-edge`} x1="80" y1="40" x2="520" y2="600" gradientUnits="userSpaceOnUse">
          <stop stopColor="white" /><stop offset=".3" stopColor="#a8e7ff" /><stop offset=".55" stopColor="white" stopOpacity=".2" /><stop offset=".8" stopColor="#d9ecff" /><stop offset="1" stopColor="white" />
        </linearGradient>
        <linearGradient id={`${id}-fold`} x1="110" y1="200" x2="470" y2="440" gradientUnits="userSpaceOnUse">
          <stop stopColor="#4091e2" stopOpacity=".5" /><stop offset=".4" stopColor="#bef6ff" stopOpacity=".8" /><stop offset=".65" stopColor="#fff" stopOpacity=".2" /><stop offset="1" stopColor="#b5daff" stopOpacity=".8" />
        </linearGradient>
      </defs>
      <path d="M-80 50C100-45 570 45 515 221C468 371 2 226 55 388C94 505 410 479 600 640L694 486C460 337 183 419 161 335C135 235 579 372 620 197C664 10 174-148-80-75Z" fill={`url(#${id}-glass)`} stroke={`url(#${id}-edge)`} strokeWidth="2" />
      <path d="M-90 116C80 10 523 110 489 221C461 314 75 215 59 347C42 476 422 495 594 610" stroke={`url(#${id}-edge)`} strokeWidth="2" />
      <path d="M57 369C53 253 494 405 566 267C472 358 158 207 152 328C149 390 304 408 417 443C270 433 94 445 57 369Z" fill={`url(#${id}-fold)`} />
      <path d="M57 369C64 465 393 430 610 602" stroke="white" strokeOpacity=".65" strokeWidth="1.5" />
    </svg>
  );
}

export function CrystalBrand({ compact = false }: { compact?: boolean }) {
  return <span className={`crystal-brand ${compact ? 'crystal-brand-small' : ''}`} aria-hidden="true"><KnowledgeMark /></span>;
}

export function KnowledgeMark({ className = '' }: { className?: string }) {
  return <img className={`knowledge-mark ${className}`} src="/brand/conhecimento.svg" alt="" aria-hidden="true" width={128} height={128} draggable={false} />;
}
