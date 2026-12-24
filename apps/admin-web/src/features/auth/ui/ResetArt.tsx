import { RefreshCw } from 'lucide-react';

/**
 * The reset pages' picture: a laptop with a padlock and a hidden password,
 * an envelope holding the link, and a refresh sign. Drawn, so it stays sharp
 * at every size.
 */
export function ResetArt({ label }: { label: string }) {
  return (
    <div className="mx-auto mt-6 mb-2 flex h-[220px] w-full max-w-[620px] items-center justify-center min-[600px]:h-[300px] min-[1024px]:my-auto min-[1024px]:h-[44vh] min-[1024px]:max-h-[430px] min-[1024px]:min-h-[250px] short:h-[36vh] short:min-h-[180px]">
      <svg viewBox="0 0 580 380" role="img" aria-label={label} className="h-full w-full overflow-visible drop-shadow-[0_22px_30px_rgba(0,0,0,0.35)]">
        <defs>
          <linearGradient id="ra-screen" x1="0" y1="0" x2="1" y2="1">
            <stop offset="0" stopColor="#1f2c74" />
            <stop offset="1" stopColor="#0f1748" />
          </linearGradient>
          <linearGradient id="ra-frame" x1="0" y1="0" x2="1" y2="1">
            <stop offset="0" stopColor="#8a7bff" />
            <stop offset="1" stopColor="#3f5cf0" />
          </linearGradient>
          <linearGradient id="ra-lock" x1="0" y1="0" x2="0" y2="1">
            <stop offset="0" stopColor="#b25cf6" />
            <stop offset="1" stopColor="#5a34e0" />
          </linearGradient>
          <linearGradient id="ra-base" x1="0" y1="0" x2="0" y2="1">
            <stop offset="0" stopColor="#d9dcf7" />
            <stop offset="1" stopColor="#8f96cc" />
          </linearGradient>
          <linearGradient id="ra-refresh" x1="0" y1="0" x2="1" y2="1">
            <stop offset="0" stopColor="#9b5cf6" />
            <stop offset="1" stopColor="#1cc8ee" />
          </linearGradient>
          <linearGradient id="ra-swoosh" x1="0" y1="0" x2="1" y2="0">
            <stop offset="0" stopColor="#22d3ee" stopOpacity="0" />
            <stop offset="0.5" stopColor="#22d3ee" stopOpacity="0.85" />
            <stop offset="1" stopColor="#7c3aed" stopOpacity="0.2" />
          </linearGradient>
          <radialGradient id="ra-glow">
            <stop offset="0" stopColor="#5b6cff" stopOpacity="0.45" />
            <stop offset="1" stopColor="#5b6cff" stopOpacity="0" />
          </radialGradient>
        </defs>

        <ellipse cx="300" cy="300" rx="270" ry="70" fill="url(#ra-glow)" />
        {/* Cyan swoosh under the laptop. */}
        <path d="M10 338 C 170 268, 400 268, 575 318" fill="none" stroke="url(#ra-swoosh)" strokeWidth="7" strokeLinecap="round" />

        {/* Laptop */}
        <rect x="150" y="38" width="310" height="210" rx="18" fill="url(#ra-frame)" />
        <rect x="160" y="48" width="290" height="190" rx="12" fill="url(#ra-screen)" />
        <path d="M160 60 L300 48 L160 200 Z" fill="#ffffff" opacity="0.04" />
        <path d="M282 116 v-16 a23 23 0 0 1 46 0 v16" fill="none" stroke="#c9a2ff" strokeWidth="10" strokeLinecap="round" />
        <rect x="268" y="110" width="74" height="58" rx="12" fill="url(#ra-lock)" />
        <circle cx="305" cy="133" r="7" fill="#1c1458" />
        <rect x="301.5" y="135" width="7" height="16" rx="3.5" fill="#1c1458" />
        <rect x="200" y="186" width="210" height="34" rx="17" fill="#ffffff" />
        <text x="305" y="212" textAnchor="middle" fontSize="26" fontWeight="800" letterSpacing="6" fill="#5a34e0" fontFamily="Arial, Helvetica, sans-serif">*****</text>
        <path d="M112 250 H498 L528 278 a7 7 0 0 1 -5 12 H87 a7 7 0 0 1 -5 -12 Z" fill="url(#ra-base)" />
        <rect x="270" y="250" width="70" height="8" rx="4" fill="#6c72ad" />

        {/* Envelope with the link */}
        <g transform="translate(36 196) rotate(-8)">
          <rect x="0" y="0" width="150" height="100" rx="12" fill="#c8bcff" />
          <rect x="18" y="-34" width="114" height="78" rx="8" fill="#ffffff" />
          <text x="75" y="-4" textAnchor="middle" fontSize="22" fontWeight="800" letterSpacing="4" fill="#5a34e0" fontFamily="Arial, Helvetica, sans-serif">****</text>
          <path d="M0 14 L75 62 L150 14 V88 a12 12 0 0 1 -12 12 H12 a12 12 0 0 1 -12 -12 Z" fill="#efecff" />
          <path d="M0 88 L58 50 M150 88 L92 50" stroke="#b9a8ff" strokeWidth="2.5" strokeLinecap="round" />
        </g>

        {/* Refresh sign */}
        <circle cx="500" cy="84" r="46" fill="url(#ra-refresh)" />
        <circle cx="500" cy="84" r="46" fill="none" stroke="#ffffff" strokeOpacity="0.35" strokeWidth="2" />
        <RefreshCw x={474} y={58} width={52} height={52} color="#ffffff" strokeWidth={2.4} />

        {/* Sparkles */}
        <circle cx="120" cy="70" r="5" fill="#22d3ee" opacity="0.8" />
        <circle cx="96" cy="128" r="3" fill="#c084fc" />
        <circle cx="548" cy="186" r="4" fill="#c084fc" opacity="0.8" />
        <circle cx="440" cy="20" r="3" fill="#22d3ee" />
      </svg>
    </div>
  );
}
