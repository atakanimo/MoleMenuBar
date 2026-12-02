import os

svg_content = """<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1024 1024" width="1024" height="1024">
  <defs>
    <!-- Background Shadow -->
    <filter id="dropShadow" x="-10%" y="-10%" width="130%" height="130%">
      <feDropShadow dx="0" dy="28" stdDeviation="34" flood-color="#000000" flood-opacity="0.6"/>
      <feDropShadow dx="0" dy="10" stdDeviation="14" flood-color="#000000" flood-opacity="0.35"/>
    </filter>

    <!-- Glows -->
    <filter id="neonGlow" x="-20%" y="-20%" width="140%" height="140%">
      <feGaussianBlur stdDeviation="7" result="blur" />
      <feComposite in="SourceGraphic" in2="blur" operator="over" />
    </filter>
    
    <filter id="sparkleGlow" x="-50%" y="-50%" width="200%" height="200%">
      <feGaussianBlur stdDeviation="12" result="blur" />
      <feComposite in="SourceGraphic" in2="blur" operator="over" />
    </filter>

    <!-- Gradients -->
    <!-- Squircle Background Gradient -->
    <linearGradient id="bgGrad" x1="0%" y1="0%" x2="100%" y2="100%">
      <stop offset="0%" stop-color="#1e1b4b"/>
      <stop offset="40%" stop-color="#111827"/>
      <stop offset="100%" stop-color="#090d16"/>
    </linearGradient>

    <!-- Top Gloss Highlight -->
    <linearGradient id="glossGrad" x1="0%" y1="0%" x2="0%" y2="100%">
      <stop offset="0%" stop-color="#ffffff" stop-opacity="0.25"/>
      <stop offset="35%" stop-color="#ffffff" stop-opacity="0.05"/>
      <stop offset="100%" stop-color="#ffffff" stop-opacity="0.0"/>
    </linearGradient>

    <!-- Outer Squircle Border Gradient -->
    <linearGradient id="borderGrad" x1="0%" y1="0%" x2="100%" y2="100%">
      <stop offset="0%" stop-color="#00f2fe" stop-opacity="0.85"/>
      <stop offset="45%" stop-color="#a855f7" stop-opacity="0.7"/>
      <stop offset="100%" stop-color="#38bdf8" stop-opacity="0.4"/>
    </linearGradient>

    <!-- Mole Fur Gradient -->
    <radialGradient id="furGrad" cx="48%" cy="38%" r="65%">
      <stop offset="0%" stop-color="#443837"/>
      <stop offset="60%" stop-color="#2a2221"/>
      <stop offset="100%" stop-color="#171212"/>
    </radialGradient>

    <radialGradient id="furHighlight" cx="50%" cy="20%" r="50%">
      <stop offset="0%" stop-color="#695755" stop-opacity="0.75"/>
      <stop offset="100%" stop-color="#2a2221" stop-opacity="0"/>
    </radialGradient>

    <!-- Cyber Jacket / Hoodie Gradient -->
    <linearGradient id="jacketGrad" x1="0%" y1="0%" x2="100%" y2="100%">
      <stop offset="0%" stop-color="#2563eb"/>
      <stop offset="50%" stop-color="#1e1b4b"/>
      <stop offset="100%" stop-color="#4f46e5"/>
    </linearGradient>

    <!-- Ear Inner Gradient -->
    <linearGradient id="earInner" x1="0%" y1="0%" x2="0%" y2="100%">
      <stop offset="0%" stop-color="#fca5a5"/>
      <stop offset="100%" stop-color="#f43f5e"/>
    </linearGradient>

    <!-- Snout Gradient -->
    <linearGradient id="snoutGrad" x1="0%" y1="0%" x2="0%" y2="100%">
      <stop offset="0%" stop-color="#fed7aa"/>
      <stop offset="55%" stop-color="#fdba74"/>
      <stop offset="100%" stop-color="#fb923c"/>
    </linearGradient>

    <!-- Nose Gradient -->
    <linearGradient id="noseGrad" x1="0%" y1="0%" x2="0%" y2="100%">
      <stop offset="0%" stop-color="#e11d48"/>
      <stop offset="65%" stop-color="#9f1239"/>
      <stop offset="100%" stop-color="#4c0519"/>
    </linearGradient>

    <!-- Sunglasses Frame Gradient -->
    <linearGradient id="glassesFrame" x1="0%" y1="0%" x2="100%" y2="100%">
      <stop offset="0%" stop-color="#00f2fe"/>
      <stop offset="50%" stop-color="#818cf8"/>
      <stop offset="100%" stop-color="#c084fc"/>
    </linearGradient>

    <!-- Sunglasses Lens Gradient -->
    <linearGradient id="lensGrad" x1="0%" y1="0%" x2="100%" y2="100%">
      <stop offset="0%" stop-color="#0f172a"/>
      <stop offset="45%" stop-color="#0369a1"/>
      <stop offset="80%" stop-color="#0ea5e9"/>
      <stop offset="100%" stop-color="#0f172a"/>
    </linearGradient>

    <!-- Lens Reflection -->
    <linearGradient id="lensReflection" x1="0%" y1="0%" x2="100%" y2="60%">
      <stop offset="0%" stop-color="#ffffff" stop-opacity="0.8"/>
      <stop offset="30%" stop-color="#38bdf8" stop-opacity="0.85"/>
      <stop offset="60%" stop-color="#0284c7" stop-opacity="0"/>
    </linearGradient>

    <!-- Broom Handle & Bristles -->
    <linearGradient id="broomStick" x1="0%" y1="0%" x2="100%" y2="100%">
      <stop offset="0%" stop-color="#f8fafc"/>
      <stop offset="50%" stop-color="#818cf8"/>
      <stop offset="100%" stop-color="#4338ca"/>
    </linearGradient>

    <linearGradient id="bristlesGrad" x1="0%" y1="0%" x2="100%" y2="100%">
      <stop offset="0%" stop-color="#38bdf8"/>
      <stop offset="40%" stop-color="#06b6d4"/>
      <stop offset="100%" stop-color="#0284c7"/>
    </linearGradient>

    <!-- Badge / Pill Gradient -->
    <linearGradient id="badgeGrad" x1="0%" y1="0%" x2="100%" y2="0%">
      <stop offset="0%" stop-color="#06b6d4"/>
      <stop offset="50%" stop-color="#6366f1"/>
      <stop offset="100%" stop-color="#a855f7"/>
    </linearGradient>

    <!-- Energy Aura Gradient -->
    <radialGradient id="energyAura" cx="50%" cy="50%" r="50%">
      <stop offset="0%" stop-color="#6366f1" stop-opacity="0.3"/>
      <stop offset="55%" stop-color="#00f2fe" stop-opacity="0.12"/>
      <stop offset="100%" stop-color="#0f172a" stop-opacity="0"/>
    </radialGradient>
  </defs>

  <!-- Base macOS App Icon Squircle (824x824 inside 1024x1024) -->
  <g filter="url(#dropShadow)">
    <rect x="100" y="100" width="824" height="824" rx="195" fill="url(#bgGrad)" />
    <!-- Border Stroke -->
    <rect x="100" y="100" width="824" height="824" rx="195" fill="none" stroke="url(#borderGrad)" stroke-width="6" />
  </g>

  <!-- Ambient Energy Circles / Tech Radar Aura -->
  <circle cx="512" cy="490" r="330" fill="url(#energyAura)" />
  <circle cx="512" cy="490" r="270" fill="none" stroke="#6366f1" stroke-width="1.5" stroke-dasharray="8 8" opacity="0.3" />
  <circle cx="512" cy="490" r="350" fill="none" stroke="#00f2fe" stroke-width="1.5" stroke-dasharray="16 12" opacity="0.25" />

  <!-- MOLE BODY & HEAD -->
  <!-- Left Ear -->
  <ellipse cx="320" cy="360" rx="66" ry="76" fill="url(#furGrad)" transform="rotate(-18 320 360)" />
  <ellipse cx="322" cy="360" rx="42" ry="52" fill="url(#earInner)" opacity="0.85" transform="rotate(-18 322 360)" />

  <!-- Right Ear -->
  <ellipse cx="704" cy="360" rx="66" ry="76" fill="url(#furGrad)" transform="rotate(18 704 360)" />
  <ellipse cx="702" cy="360" rx="42" ry="52" fill="url(#earInner)" opacity="0.85" transform="rotate(18 702 360)" />

  <!-- Shoulders & Cyber Hoodie Base -->
  <path d="M 220 860 L 220 740 C 220 620, 350 580, 512 580 C 674 580, 804 620, 804 740 L 804 860 Z" fill="url(#furGrad)" />
  <!-- Stylish Cyber Hoodie Collar -->
  <path d="M 330 730 Q 512 800 694 730 Q 640 680 512 685 Q 380 680 330 730 Z" fill="url(#jacketGrad)" opacity="0.9" />
  <path d="M 512 690 L 512 790" stroke="#00f2fe" stroke-width="3" stroke-linecap="round" opacity="0.8"/>

  <!-- Head Base -->
  <circle cx="512" cy="480" r="195" fill="url(#furGrad)" />
  <ellipse cx="512" cy="390" rx="140" ry="75" fill="url(#furHighlight)" />

  <!-- Cool Ata Hair Tuft (Atakan style haircut) -->
  <path d="M 465 290 C 485 240, 518 235, 532 260 C 550 242, 574 250, 565 295 Z" fill="#2a2221" />
  <path d="M 480 282 C 500 248, 522 245, 532 262" stroke="#00f2fe" stroke-width="3.5" stroke-linecap="round" fill="none" opacity="0.8"/>

  <!-- SUNGLASSES (AtaMo Sleek Shades) -->
  <g filter="url(#neonGlow)">
    <!-- Bridge -->
    <path d="M 480 440 Q 512 432 544 440" stroke="url(#glassesFrame)" stroke-width="12" stroke-linecap="round" fill="none"/>
    
    <!-- Left Frame & Lens -->
    <rect x="330" y="405" width="150" height="92" rx="30" fill="url(#glassesFrame)" />
    <rect x="336" y="411" width="138" height="80" rx="24" fill="url(#lensGrad)" />
    <!-- Left Lens Reflection Sheen -->
    <path d="M 345 420 L 440 420 L 380 482 L 345 482 Z" fill="url(#lensReflection)" />
    <line x1="445" y1="422" x2="425" y2="465" stroke="#ffffff" stroke-width="4.5" stroke-linecap="round" opacity="0.9"/>

    <!-- Right Frame & Lens -->
    <rect x="544" y="405" width="150" height="92" rx="30" fill="url(#glassesFrame)" />
    <rect x="550" y="411" width="138" height="80" rx="24" fill="url(#lensGrad)" />
    <!-- Right Lens Reflection Sheen -->
    <path d="M 560 420 L 655 420 L 595 482 L 560 482 Z" fill="url(#lensReflection)" />
    <line x1="660" y1="422" x2="640" y2="465" stroke="#ffffff" stroke-width="4.5" stroke-linecap="round" opacity="0.9"/>
  </g>

  <!-- SNOUT -->
  <ellipse cx="512" cy="542" rx="88" ry="58" fill="url(#snoutGrad)" />
  <ellipse cx="512" cy="536" rx="76" ry="42" fill="#fde047" opacity="0.18" />

  <!-- NOSE -->
  <ellipse cx="512" cy="518" rx="33" ry="23" fill="url(#noseGrad)" />
  <!-- Nose Specular Highlight -->
  <ellipse cx="503" cy="512" rx="9" ry="5" fill="#ffffff" opacity="0.9" />

  <!-- Confident Smile / Mouth -->
  <path d="M 490 568 Q 512 584 534 568" stroke="#78350f" stroke-width="5" stroke-linecap="round" fill="none" />

  <!-- Whiskers -->
  <!-- Left Whiskers -->
  <path d="M 400 530 Q 335 525 275 540" stroke="#e2e8f0" stroke-width="3.5" stroke-linecap="round" fill="none" opacity="0.8"/>
  <path d="M 395 548 Q 330 558 270 575" stroke="#e2e8f0" stroke-width="3.5" stroke-linecap="round" fill="none" opacity="0.8"/>
  <path d="M 400 565 Q 340 585 285 610" stroke="#e2e8f0" stroke-width="3.5" stroke-linecap="round" fill="none" opacity="0.8"/>

  <!-- Right Whiskers -->
  <path d="M 624 530 Q 689 525 749 540" stroke="#e2e8f0" stroke-width="3.5" stroke-linecap="round" fill="none" opacity="0.8"/>
  <path d="M 629 548 Q 694 558 754 575" stroke="#e2e8f0" stroke-width="3.5" stroke-linecap="round" fill="none" opacity="0.8"/>
  <path d="M 624 565 Q 684 585 739 610" stroke="#e2e8f0" stroke-width="3.5" stroke-linecap="round" fill="none" opacity="0.8"/>

  <!-- HIGH-TECH BROOM & RIGHT PAW (Holding the tool naturally at chest/waist level) -->
  <g filter="url(#sparkleGlow)">
    <!-- Laser Broom Handle -->
    <line x1="620" y1="590" x2="790" y2="760" stroke="url(#broomStick)" stroke-width="14" stroke-linecap="round"/>
    <circle cx="620" cy="590" r="10" fill="#00f2fe" />
    
    <!-- Cyber Broom Head / Sweeper -->
    <path d="M 750 720 L 850 820 C 865 835, 860 855, 830 865 C 800 875, 770 850, 740 790 Z" fill="url(#bristlesGrad)" />
    <!-- Glowing neon clean sweep trail -->
    <path d="M 740 835 Q 815 885 885 850" stroke="#00f2fe" stroke-width="8" stroke-linecap="round" fill="none" opacity="0.95"/>
    <path d="M 720 805 Q 790 865 865 825" stroke="#c084fc" stroke-width="5" stroke-linecap="round" fill="none" opacity="0.85"/>
  </g>

  <!-- Right Paw gripping the broom -->
  <g>
    <ellipse cx="645" cy="625" rx="42" ry="34" fill="url(#snoutGrad)" transform="rotate(35 645 625)" />
    <!-- Claws / Paw pads -->
    <circle cx="635" cy="605" r="7" fill="#f8fafc" />
    <circle cx="655" cy="615" r="7" fill="#f8fafc" />
    <circle cx="662" cy="635" r="7" fill="#f8fafc" />
  </g>

  <!-- Left Paw (Cool greeting/resting pose) -->
  <g>
    <ellipse cx="320" cy="670" rx="52" ry="38" fill="url(#snoutGrad)" transform="rotate(-15 320 670)" />
    <circle cx="282" cy="672" r="7.5" fill="#f8fafc" />
    <circle cx="298" cy="654" r="7.5" fill="#f8fafc" />
    <circle cx="318" cy="646" r="7.5" fill="#f8fafc" />
  </g>

  <!-- CLEANING SPARKLES & STARS -->
  <!-- Star 1 Top Right -->
  <path d="M 770 230 Q 770 265 805 265 Q 770 265 770 300 Q 770 265 735 265 Q 770 265 770 230 Z" fill="#00f2fe" filter="url(#sparkleGlow)"/>
  <circle cx="770" cy="265" r="6" fill="#ffffff" />

  <!-- Star 2 Top Left -->
  <path d="M 235 250 Q 235 280 265 280 Q 235 280 235 310 Q 235 280 205 280 Q 235 280 235 250 Z" fill="#facc15" filter="url(#sparkleGlow)"/>
  <circle cx="235" cy="280" r="5" fill="#ffffff" />

  <!-- Star 3 Right Floating -->
  <path d="M 865 470 Q 865 490 885 490 Q 865 490 865 510 Q 865 490 845 490 Q 865 490 865 470 Z" fill="#c084fc" filter="url(#sparkleGlow)"/>

  <!-- Star 4 Bottom Left -->
  <path d="M 185 640 Q 185 660 205 660 Q 185 660 185 680 Q 185 660 165 660 Q 185 660 185 640 Z" fill="#38bdf8" filter="url(#sparkleGlow)"/>

  <!-- Mini Dust Particles Cleaned (Cyber Dots) -->
  <circle cx="730" cy="210" r="4" fill="#38bdf8" opacity="0.7"/>
  <circle cx="830" cy="370" r="3.5" fill="#818cf8" opacity="0.6"/>
  <circle cx="170" cy="370" r="4" fill="#f472b6" opacity="0.7"/>
  <circle cx="200" cy="560" r="3" fill="#38bdf8" opacity="0.6"/>

  <!-- "ATAMO" PILL EMBLEM (Bottom Center) -->
  <g filter="url(#dropShadow)">
    <rect x="332" y="765" width="360" height="88" rx="44" fill="url(#badgeGrad)" />
    <rect x="332" y="765" width="360" height="88" rx="44" fill="none" stroke="#ffffff" stroke-width="2.5" opacity="0.6" />
    
    <!-- Mini sparkle in badge -->
    <path d="M 370 809 Q 370 819 380 819 Q 370 819 370 829 Q 370 819 360 819 Q 370 819 370 809 Z" fill="#ffffff" />
    
    <!-- AtaMo Text -->
    <text x="522" y="825" 
          text-anchor="middle" 
          font-family="-apple-system, BlinkMacSystemFont, 'SF Pro Display', 'Helvetica Neue', Arial, sans-serif" 
          font-weight="900" 
          font-size="46" 
          letter-spacing="5" 
          fill="#ffffff">ATAMO</text>
  </g>

  <!-- Top Glass Sheen on Squircle (Apple HIG style) -->
  <path d="M 104 295 C 104 185, 185 104, 295 104 L 729 104 C 839 104, 920 185, 920 295 L 920 400 C 650 480, 370 480, 104 400 Z" fill="url(#glossGrad)" />
</svg>
"""

with open("/Users/atakanatabey/Projects/MoleMenuBar/Resources/AppIcon.svg", "w") as f:
    f.write(svg_content)

print("Updated AppIcon.svg successfully!")
