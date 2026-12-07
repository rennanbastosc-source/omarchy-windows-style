<svg xmlns="http://www.w3.org/2000/svg" width="512" height="512" viewBox="0 0 512 512">
  <title>Show Desktop</title>
  <desc>A monitor seen from the front, its screen showing only the wallpaper, with an arrow pointing down onto a line: every window minimized. Each piece has a hard shadow.</desc>
  <defs>
    <linearGradient id="wall" x1="0" y1="0" x2="1" y2="1">
      <stop stop-color="{{ icon_main }}"/>
      <stop offset="1" stop-color="{{ icon_main_end }}"/>
    </linearGradient>
  </defs>
  <g transform="translate(256 256) scale(1.2) translate(-256 -256)">
    <!-- Stand and foot. -->
    <rect x="226" y="340" width="60" height="44" fill="{{ icon_shadow }}" transform="translate(0 8)"/>
    <rect x="226" y="340" width="60" height="44" fill="{{ icon_ink }}"/>
    <rect x="166" y="378" width="180" height="30" rx="15" fill="{{ icon_shadow }}" transform="translate(0 8)"/>
    <rect x="166" y="378" width="180" height="30" rx="15" fill="{{ icon_paper }}"/>
    <!-- The monitor. -->
    <rect x="86" y="104" width="340" height="244" rx="22" fill="{{ icon_shadow }}" transform="translate(0 8)"/>
    <rect x="86" y="104" width="340" height="244" rx="22" fill="{{ icon_paper }}"/>
    <!-- The screen: nothing but the wallpaper. -->
    <rect x="112" y="130" width="288" height="192" rx="12" fill="url(#wall)"/>
    <!-- Arrow down onto a line: minimize everything. -->
    <g fill="none" stroke-linecap="round" stroke-linejoin="round" stroke-width="22">
      <g stroke="{{ icon_shadow }}" transform="translate(0 6)">
        <path d="M256 160 V256 M216 218 L256 258 L296 218"/>
        <path d="M200 294 H312"/>
      </g>
      <g stroke="{{ icon_paper }}">
        <path d="M256 160 V256 M216 218 L256 258 L296 218"/>
        <path d="M200 294 H312"/>
      </g>
    </g>
  </g>
</svg>
