import type { RefObject } from 'react';

interface AuthMascotProps {
  speechText: string;
  mascotCardRef: RefObject<HTMLDivElement | null>;
  cardTilt: { rot: number; x: number; y: number };
  pupilOffset: { x: number; y: number };
  penOffset: { x: number; y: number };
  isPasswordFocused: boolean;
  isPasswordVisible: boolean;
}

export function AuthMascot({
  speechText,
  mascotCardRef,
  cardTilt,
  pupilOffset,
  penOffset,
  isPasswordFocused,
  isPasswordVisible,
}: AuthMascotProps) {
  const handLeftTransform = !isPasswordFocused
    ? 'translate(0px, 68px)'
    : 'translate(0px, 0px)';
  const handRightTransform = !isPasswordFocused
    ? 'translate(0px, 68px)'
    : isPasswordVisible
      ? 'translate(10px, 34px)'
      : 'translate(0px, 0px)';
  const pupilTransform = `translate(${pupilOffset.x.toFixed(1)}px, ${pupilOffset.y.toFixed(1)}px)`;

  return (
    <section className="lg:col-span-5 flex flex-col items-center gap-5 text-center">
      {/* Speech Bubble */}
      <div
        id="mascot-speech"
        className="px-5 py-3 rounded-[20px] bg-white text-[#241041] border-2 border-[#241041] shadow-[4px_4px_0px_#6DB33F] max-w-xs transition-transform duration-100"
      >
        <p className="text-base font-semibold leading-snug text-[#241041]">
          {speechText}
        </p>
      </div>

      {/* Animated Cartoon Spring-Leaf Pen Mascot */}
      <div
        ref={mascotCardRef}
        style={{
          transform: `rotate(${cardTilt.rot.toFixed(2)}deg) translate(${cardTilt.x.toFixed(1)}px, ${cardTilt.y.toFixed(1)}px)`,
        }}
        className="mascot-tilt w-72 h-72 rounded-[20px] bg-[#392757] border-2 border-[#6DB33F] shadow-[4px_4px_0px_#6DB33F] flex items-center justify-center p-4"
      >
        <svg
          viewBox="0 0 260 260"
          className="w-full h-full"
          role="img"
          aria-label="Linh vật chiếc lá SpringLeaf tương tác theo chuột và bàn phím"
        >
          {/* Floating Code Sparkles */}
          <g className="mascot-part">
            <circle
              cx="38"
              cy="54"
              r="6"
              fill="#6DB33F"
              stroke="#241041"
              strokeWidth="3"
            />
            <rect
              x="208"
              y="46"
              width="14"
              height="14"
              rx="4"
              fill="#F59E0B"
              stroke="#241041"
              strokeWidth="3"
            />
            <path
              d="M 218 196 L 228 206 L 218 216"
              fill="none"
              stroke="#6DB33F"
              strokeWidth="4"
              strokeLinecap="round"
              strokeLinejoin="round"
            />
            <path
              d="M 42 196 L 32 206 L 42 216"
              fill="none"
              stroke="#ECDCFF"
              strokeWidth="4"
              strokeLinecap="round"
              strokeLinejoin="round"
            />
          </g>

          {/* Mascot Body (Spring Leaf Character) */}
          <g className="mascot-part">
            {/* Leaf Stem / Pen Tip Crown */}
            <path
              d="M 130 22 C 142 36, 142 52, 130 62 C 118 52, 118 36, 130 22 Z"
              fill="#6DB33F"
              stroke="#241041"
              strokeWidth="4"
            />
            {/* Main Rounded Leaf Head */}
            <rect
              x="52"
              y="54"
              width="156"
              height="146"
              rx="68"
              fill="#6DB33F"
              stroke="#241041"
              strokeWidth="5"
            />
            {/* Inner Leaf Highlight */}
            <path
              d="M 74 84 C 82 68, 102 64, 118 66"
              fill="none"
              stroke="#99F89B"
              strokeWidth="5"
              strokeLinecap="round"
            />

            {/* Left Eye */}
            <circle
              cx="98"
              cy="118"
              r="22"
              fill="#FFFFFF"
              stroke="#241041"
              strokeWidth="4"
            />
            <g className="mascot-pupil" style={{ transform: pupilTransform }}>
              <circle cx="98" cy="118" r="10" fill="#241041" />
              <circle cx="102" cy="114" r="3.5" fill="#FFFFFF" />
            </g>

            {/* Right Eye */}
            <circle
              cx="162"
              cy="118"
              r="22"
              fill="#FFFFFF"
              stroke="#241041"
              strokeWidth="4"
            />
            <g className="mascot-pupil" style={{ transform: pupilTransform }}>
              <circle cx="162" cy="118" r="10" fill="#241041" />
              <circle cx="166" cy="114" r="3.5" fill="#FFFFFF" />
            </g>

            {/* Cheeks */}
            <ellipse
              cx="74"
              cy="144"
              rx="9"
              ry="5"
              fill="#FFB1C4"
              opacity="0.85"
            />
            <ellipse
              cx="186"
              cy="144"
              rx="9"
              ry="5"
              fill="#FFB1C4"
              opacity="0.85"
            />

            {/* Mouth */}
            <path
              className="mascot-part"
              d="M 114 152 Q 130 166 146 152"
              fill="none"
              stroke="#241041"
              strokeWidth="5"
              strokeLinecap="round"
            />
          </g>

          {/* Left Hand */}
          <g className="mascot-part" style={{ transform: handLeftTransform }}>
            <rect
              x="70"
              y="102"
              width="46"
              height="36"
              rx="18"
              fill="#ECDCFF"
              stroke="#241041"
              strokeWidth="4"
            />
            <line
              x1="84"
              y1="104"
              x2="84"
              y2="116"
              stroke="#241041"
              strokeWidth="3"
              strokeLinecap="round"
            />
            <line
              x1="96"
              y1="104"
              x2="96"
              y2="116"
              stroke="#241041"
              strokeWidth="3"
              strokeLinecap="round"
            />
          </g>

          {/* Right Hand */}
          <g className="mascot-part" style={{ transform: handRightTransform }}>
            <rect
              x="144"
              y="102"
              width="46"
              height="36"
              rx="18"
              fill="#ECDCFF"
              stroke="#241041"
              strokeWidth="4"
            />
            <line
              x1="164"
              y1="104"
              x2="164"
              y2="116"
              stroke="#241041"
              strokeWidth="3"
              strokeLinecap="round"
            />
            <line
              x1="176"
              y1="104"
              x2="176"
              y2="116"
              stroke="#241041"
              strokeWidth="3"
              strokeLinecap="round"
            />
          </g>

          {/* Leaf Pen Held at Bottom */}
          <g
            className="mascot-part"
            style={{
              transform: `translate(${penOffset.x}px, ${penOffset.y}px)`,
            }}
          >
            <rect
              x="92"
              y="210"
              width="76"
              height="18"
              rx="9"
              fill="#241041"
              stroke="#FFFFFF"
              strokeWidth="2"
            />
            <polygon
              points="168,210 192,219 168,228"
              fill="#F59E0B"
              stroke="#241041"
              strokeWidth="3"
            />
          </g>
        </svg>
      </div>

      <p className="text-[15px] leading-relaxed text-[#F7EDFF] max-w-xs">
        Lia chuột hoặc nhập tài khoản, mật khẩu để xem linh vật SpringLeaf
        phản ứng theo thời gian thực!
      </p>
    </section>
  );
}
