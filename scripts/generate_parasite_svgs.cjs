const fs = require('fs');
const path = require('path');

const targetDir = path.join(__dirname, '..', 'workspace', '2026-10-27_parasite-survival-gdd', 'assets');
if (!fs.existsSync(targetDir)) {
  fs.mkdirSync(targetDir, { recursive: true });
}

function createSvgHeader(title, subtitle, badges, width = 1200, height = 650) {
  let badgeX = 30;
  let badgesHtml = badges.map(b => {
    const w = b.text.length * 8 + 24;
    const res = `
      <rect x="${badgeX}" y="70" width="${w}" height="24" rx="6" fill="#131d2e" stroke="${b.color || '#38bdf8'}" stroke-width="1"/>
      <text x="${badgeX + 12}" y="86" fill="${b.color || '#e0f2fe'}" font-size="12" font-weight="600">${b.text}</text>
    `;
    badgeX += w + 12;
    return res;
  }).join('');

  return `
<svg xmlns="http://www.w3.org/2000/svg" width="${width}" height="${height}" viewBox="0 0 ${width} ${height}" font-family="Segoe UI, Inter, system-ui, sans-serif">
  <defs>
    <linearGradient id="bgGrad" x1="0" y1="0" x2="0" y2="1">
      <stop offset="0%" stop-color="#070b14"/>
      <stop offset="100%" stop-color="#0f172a"/>
    </linearGradient>
    <linearGradient id="podiumGrad" x1="0" y1="0" x2="1" y2="0">
      <stop offset="0%" stop-color="#1e293b"/>
      <stop offset="50%" stop-color="#334155"/>
      <stop offset="100%" stop-color="#1e293b"/>
    </linearGradient>
    <filter id="glowGreen" x="-20%" y="-20%" width="140%" height="140%">
      <feGaussianBlur stdDeviation="6" result="blur" />
      <feComposite in="SourceGraphic" in2="blur" operator="over" />
    </filter>
    <filter id="glowRed" x="-20%" y="-20%" width="140%" height="140%">
      <feGaussianBlur stdDeviation="6" result="blur" />
      <feComposite in="SourceGraphic" in2="blur" operator="over" />
    </filter>
    <filter id="glowAmber" x="-20%" y="-20%" width="140%" height="140%">
      <feGaussianBlur stdDeviation="6" result="blur" />
      <feComposite in="SourceGraphic" in2="blur" operator="over" />
    </filter>
    <pattern id="grid" width="30" height="30" patternUnits="userSpaceOnUse">
      <path d="M 30 0 L 0 0 0 30" fill="none" stroke="#1e293b" stroke-width="0.7" opacity="0.6"/>
    </pattern>
  </defs>

  <!-- Background -->
  <rect width="100%" height="100%" fill="url(#bgGrad)"/>
  <rect width="100%" height="100%" fill="url(#grid)"/>

  <!-- Header -->
  <text x="30" y="38" fill="#f8fafc" font-size="22" font-weight="800" letter-spacing="0.5">${title}</text>
  <text x="30" y="58" fill="#94a3b8" font-size="13">${subtitle}</text>
  ${badgesHtml}
  `;
}

// 1. MODEL DRONE (PARASITE INFECTED CIVILIAN)
function generateDroneSvg() {
  const header = createSvgHeader(
    'MODEL BLUEPRINT: INFECTED DRONE (CORDYCEPS-X)',
    'Roblox Rig: R15/R6 Standard · Bounding Box: 4.5 x 5.2 x 2.2 Studs · ServerStorage.ParasiteNPCs.Drone',
    [
      { text: 'Tier 1 · Common Swarm', color: '#10b981' },
      { text: 'HP: 120', color: '#38bdf8' },
      { text: 'Speed: 16 WalkSpeed (Enraged 22)', color: '#f59e0b' },
      { text: 'Weakness: Headshot & UV Light', color: '#ec4899' },
      { text: 'Infection Rate: +8%/Hit', color: '#ef4444' }
    ]
  );

  const content = `
    <!-- Floor & Stud Grid Scale -->
    <ellipse cx="280" cy="540" rx="160" ry="35" fill="#000000" opacity="0.6"/>
    <ellipse cx="280" cy="540" rx="140" ry="28" fill="url(#podiumGrad)" stroke="#38bdf8" stroke-width="1.5" stroke-dasharray="6,4"/>
    
    <!-- Stud Height Ruler -->
    <g transform="translate(60, 200)">
      <line x1="0" y1="340" x2="0" y2="0" stroke="#475569" stroke-width="2"/>
      <text x="-15" y="-10" fill="#94a3b8" font-size="11" font-weight="700">STUDS</text>
      ${[0, 1, 2, 3, 4, 5, 6].map(i => `
        <line x1="-5" y1="${340 - i * 55}" x2="5" y2="${340 - i * 55}" stroke="#64748b" stroke-width="1.5"/>
        <text x="-18" y="${340 - i * 55 + 4}" fill="#64748b" font-size="11" text-anchor="end">${i}</text>
      `).join('')}
    </g>

    <!-- Isometric Character Diagram (Infected Drone) -->
    <g id="drone-character" transform="translate(180, 150)">
      <!-- Left Leg (Standard Dark Pants) -->
      <polygon points="60,330 90,315 90,390 60,405" fill="#1e293b" stroke="#0f172a"/>
      <polygon points="60,330 30,315 30,390 60,405" fill="#334155" stroke="#0f172a"/>
      <polygon points="60,330 90,315 60,300 30,315" fill="#475569" stroke="#0f172a"/>
      
      <!-- Right Leg (Infected with Spore tendrils) -->
      <polygon points="140,320 170,305 170,380 140,395" fill="#152824" stroke="#064e3b"/>
      <polygon points="140,320 110,305 110,380 140,395" fill="#065f46" stroke="#064e3b"/>
      <!-- Fungal Growth on Right Knee -->
      <circle cx="140" cy="350" r="14" fill="#10b981" filter="url(#glowGreen)" opacity="0.85"/>
      <circle cx="150" cy="342" r="8" fill="#34d399"/>
      <circle cx="132" cy="356" r="6" fill="#059669"/>

      <!-- Torso (Ruptured Lab Coat & Ribcage Parasite) -->
      <polygon points="100,180 170,145 170,290 100,325" fill="#334155" stroke="#1e293b" stroke-width="1.5"/>
      <polygon points="100,180 30,145 30,290 100,325" fill="#475569" stroke="#1e293b" stroke-width="1.5"/>
      <polygon points="100,180 170,145 100,110 30,145" fill="#64748b" stroke="#1e293b" stroke-width="1.5"/>
      <!-- Bio-corrosion Stains & Tendrils -->
      <path d="M 100 210 Q 140 240 130 280 Q 120 310 100 325" fill="none" stroke="#10b981" stroke-width="4" stroke-linecap="round"/>
      <path d="M 80 180 Q 50 220 60 270" fill="none" stroke="#059669" stroke-width="3"/>
      <circle cx="120" cy="230" r="12" fill="#ef4444" filter="url(#glowRed)" opacity="0.9"/>
      <text x="120" y="234" fill="#ffffff" font-size="8" font-weight="bold" text-anchor="middle">CORE</text>

      <!-- Left Arm (Normal reaching) -->
      <polygon points="20,160 -10,145 -10,250 20,265" fill="#475569" stroke="#1e293b"/>
      <polygon points="20,160 50,145 50,250 20,265" fill="#334155" stroke="#1e293b"/>

      <!-- Right Arm (Mutated Parasite Claw) -->
      <polygon points="180,160 230,135 250,260 200,285" fill="#064e3b" stroke="#022c22"/>
      <path d="M 230 260 L 270 310 L 260 320 L 225 275" fill="#047857" stroke="#10b981"/>
      <path d="M 240 260 L 290 295 L 285 305 L 235 275" fill="#059669" stroke="#10b981"/>
      <path d="M 220 265 L 255 330 L 245 335 L 215 280" fill="#047857" stroke="#34d399"/>

      <!-- Head (Split Jaw & Parasite Eye) -->
      <polygon points="100,105 145,82 145,152 100,175" fill="#64748b" stroke="#1e293b"/>
      <polygon points="100,105 55,82 55,152 100,175" fill="#94a3b8" stroke="#1e293b"/>
      <polygon points="100,105 145,82 100,60 55,82" fill="#cbd5e1" stroke="#1e293b"/>
      <!-- Parasitic Split-Face & Tendril Eruption -->
      <path d="M 95 100 Q 140 70 170 50 Q 150 90 120 120 Z" fill="#065f46" stroke="#10b981" stroke-width="1.5"/>
      <circle cx="115" cy="110" r="6" fill="#10b981" filter="url(#glowGreen)"/>
      <circle cx="135" cy="85" r="4" fill="#34d399"/>
      <path d="M 120 70 Q 150 20 160 -10 Q 140 20 130 50" fill="none" stroke="#10b981" stroke-width="4" stroke-linecap="round"/>
      <path d="M 110 65 Q 125 15 115 -15" fill="none" stroke="#059669" stroke-width="2.5" stroke-linecap="round"/>
    </g>

    <!-- Part Breakdown & Hitbox Callouts -->
    <g transform="translate(560, 130)">
      <!-- Panel 1: Hitbox & Multipliers -->
      <rect x="0" y="0" width="300" height="230" rx="8" fill="#0f172a" stroke="#334155" stroke-width="1.5"/>
      <text x="18" y="28" fill="#38bdf8" font-size="14" font-weight="700">HITBOX & DAMAGE MULTIPLIERS</text>
      
      <circle cx="28" cy="60" r="8" fill="#ef4444"/>
      <text x="46" y="64" fill="#f8fafc" font-size="12" font-weight="600">Head / Parasite Core: <tspan fill="#ef4444">2.5x DMG</tspan></text>
      <text x="46" y="80" fill="#94a3b8" font-size="11">Insta-kills tentacle sprouting if hit by Fire/UV</text>

      <circle cx="28" cy="110" r="8" fill="#f59e0b"/>
      <text x="46" y="114" fill="#f8fafc" font-size="12" font-weight="600">Torso / Ribcage: <tspan fill="#f59e0b">1.0x DMG</tspan></text>
      <text x="46" y="130" fill="#94a3b8" font-size="11">Standard health pool. Knockback applies</text>

      <circle cx="28" cy="160" r="8" fill="#10b981"/>
      <text x="46" y="164" fill="#f8fafc" font-size="12" font-weight="600">Mutated Claw Arm: <tspan fill="#10b981">0.75x DMG</tspan></text>
      <text x="46" y="180" fill="#94a3b8" font-size="11">Can be severed with Shotgun/Axe (Reduces DPS 50%)</text>

      <circle cx="28" cy="205" r="8" fill="#64748b"/>
      <text x="46" y="209" fill="#f8fafc" font-size="12" font-weight="600">Legs: <tspan fill="#94a3b8">0.6x DMG (Cripple @ 50 DMG)</tspan></text>

      <!-- Panel 2: Motor6D Hierarchy -->
      <rect x="320" y="0" width="280" height="230" rx="8" fill="#0f172a" stroke="#334155" stroke-width="1.5"/>
      <text x="338" y="28" fill="#a855f7" font-size="14" font-weight="700">ROBLOX MOTOR6D RIG TREE</text>
      <text x="338" y="55" fill="#e2e8f0" font-size="11" font-family="monospace">
        HumanoidRootPart [Root]
        └── LowerTorso (RootJoint)
            ├── UpperTorso (Waist)
            │   ├── Head (Neck)
            │   │   └── ParasiteTendril_M6D
            │   ├── LeftUpperArm (LeftShoulder)
            │   └── RightUpperArm (RightShoulder)
            │       └── MutatedBlade_M6D
            ├── LeftUpperLeg (LeftHip)
            └── RightUpperLeg (RightHip)
      </text>
      <rect x="338" y="175" width="244" height="40" rx="4" fill="#1e1b4b" stroke="#6366f1"/>
      <text x="348" y="193" fill="#c7d2fe" font-size="10.5">Attachments: SporeEmitter, BleedFX</text>
      <text x="348" y="207" fill="#a5b4fc" font-size="10.5">CollisionGroup: "HostileNPC"</text>

      <!-- Panel 3: Behavior State Machine -->
      <rect x="0" y="250" width="600" height="230" rx="8" fill="#0f172a" stroke="#334155" stroke-width="1.5"/>
      <text x="18" y="278" fill="#eab308" font-size="14" font-weight="700">AI BEHAVIOR STATE MACHINE (ZERO-LAG PATHFINDING)</text>
      
      <!-- Flow Nodes -->
      <g transform="translate(20, 295)">
        <!-- Node 1: Dormant/Wander -->
        <rect x="0" y="0" width="120" height="50" rx="6" fill="#1e293b" stroke="#64748b"/>
        <text x="60" y="24" fill="#f8fafc" font-size="11" font-weight="700" text-anchor="middle">1. WANDER</text>
        <text x="60" y="38" fill="#94a3b8" font-size="9" text-anchor="middle">Rnd point (8 stud)</text>

        <!-- Arrow -->
        <path d="M 120 25 L 145 25" stroke="#38bdf8" stroke-width="2" marker-end="url(#arrow)"/>
        <text x="133" y="18" fill="#38bdf8" font-size="8" text-anchor="middle">Sight</text>

        <!-- Node 2: Alert / Aggro -->
        <rect x="150" y="0" width="125" height="50" rx="6" fill="#1e293b" stroke="#f59e0b"/>
        <text x="212" y="24" fill="#f8fafc" font-size="11" font-weight="700" text-anchor="middle">2. AGGRO CHASE</text>
        <text x="212" y="38" fill="#f59e0b" font-size="9" text-anchor="middle">Direct MoveTo()</text>

        <!-- Arrow -->
        <path d="M 275 25 L 300 25" stroke="#ef4444" stroke-width="2"/>
        <text x="288" y="18" fill="#ef4444" font-size="8" text-anchor="middle">&lt; 4 stud</text>

        <!-- Node 3: Attack / Lunge -->
        <rect x="305" y="0" width="125" height="50" rx="6" fill="#450a0a" stroke="#ef4444"/>
        <text x="367" y="24" fill="#fecaca" font-size="11" font-weight="700" text-anchor="middle">3. CLAW SLASH</text>
        <text x="367" y="38" fill="#ef4444" font-size="9" text-anchor="middle">25 DMG + 8% Infec</text>

        <!-- Arrow to Berserk -->
        <path d="M 367 50 L 367 75 L 430 75" stroke="#a855f7" stroke-width="2"/>
        
        <!-- Node 4: Berserk / Headburst -->
        <rect x="430" y="50" width="125" height="50" rx="6" fill="#2e1065" stroke="#a855f7"/>
        <text x="492" y="74" fill="#e9d5ff" font-size="10.5" font-weight="700" text-anchor="middle">4. HEAD-BURST</text>
        <text x="492" y="88" fill="#c084fc" font-size="9" text-anchor="middle">+50% Spd, Tentacle Whip</text>
      </g>

      <text x="18" y="445" fill="#64748b" font-size="11">
        * Anti-Lag Protocol: No PathfindingService spam. When direct raycast to survivor is clear, MoveTo(Target.Position) is updated at 0.5s intervals.
      </text>
      <text x="18" y="463" fill="#64748b" font-size="11">
        * Network Owner: SetNetworkOwner(nil) executed on spawn to guarantee 60 FPS physics sync.
      </text>
    </g>
  </svg>
  `;

  return header + content;
}

// 2. MODEL SPORE SPITTER
function generateSpitterSvg() {
  const header = createSvgHeader(
    'MODEL BLUEPRINT: SPORE SPITTER (ARTILLERY CLASS)',
    'Roblox Rig: R15 Mutated · Bounding Box: 4.8 x 5.8 x 3.0 Studs · ServerStorage.ParasiteNPCs.Spitter',
    [
      { text: 'Tier 2 · Ranged Threat', color: '#10b981' },
      { text: 'HP: 180', color: '#38bdf8' },
      { text: 'Attack Range: 60 Studs', color: '#f59e0b' },
      { text: 'AoE Acid Pool: 15s Duration', color: '#ec4899' },
      { text: 'Spore Gas: Blinds Survivors', color: '#a855f7' }
    ]
  );

  const content = `
    <!-- Floor & Stud Grid Scale -->
    <ellipse cx="280" cy="540" rx="160" ry="35" fill="#000000" opacity="0.6"/>
    <ellipse cx="280" cy="540" rx="140" ry="28" fill="url(#podiumGrad)" stroke="#10b981" stroke-width="1.5" stroke-dasharray="6,4"/>
    
    <!-- Stud Height Ruler -->
    <g transform="translate(60, 200)">
      <line x1="0" y1="340" x2="0" y2="0" stroke="#475569" stroke-width="2"/>
      <text x="-15" y="-10" fill="#94a3b8" font-size="11" font-weight="700">STUDS</text>
      ${[0, 1, 2, 3, 4, 5, 6].map(i => `
        <line x1="-5" y1="${340 - i * 55}" x2="5" y2="${340 - i * 55}" stroke="#64748b" stroke-width="1.5"/>
        <text x="-18" y="${340 - i * 55 + 4}" fill="#64748b" font-size="11" text-anchor="end">${i}</text>
      `).join('')}
    </g>

    <!-- Isometric Character Diagram (Spore Spitter) -->
    <g id="spitter-character" transform="translate(180, 140)">
      <!-- Legs (Digitigrade hunched stance) -->
      <polygon points="60,340 90,325 80,410 50,420" fill="#132a1e" stroke="#064e3b"/>
      <polygon points="140,330 170,315 160,400 130,415" fill="#1e3a2b" stroke="#064e3b"/>

      <!-- Hunched Torso with Huge Bulbous Throat Sac -->
      <polygon points="100,190 180,150 170,290 90,330" fill="#1e293b" stroke="#0f172a" stroke-width="1.5"/>
      <polygon points="100,190 20,150 20,290 90,330" fill="#334155" stroke="#0f172a" stroke-width="1.5"/>

      <!-- Giant Bioluminescent Acid Throat Bulb -->
      <ellipse cx="105" cy="180" rx="45" ry="55" fill="#10b981" filter="url(#glowGreen)" opacity="0.9"/>
      <ellipse cx="105" cy="180" rx="35" ry="45" fill="#34d399"/>
      <ellipse cx="112" cy="170" rx="15" ry="20" fill="#a7f3d0"/>
      <!-- Veins on Throat Sac -->
      <path d="M 80 150 Q 95 180 85 210" stroke="#064e3b" stroke-width="2.5" fill="none"/>
      <path d="M 125 150 Q 115 180 130 215" stroke="#064e3b" stroke-width="2.5" fill="none"/>

      <!-- Extended Jaw & Acid Spit Projectile Line -->
      <path d="M 90 120 L 140 100 L 150 140 L 95 150 Z" fill="#047857" stroke="#10b981"/>
      <!-- Acid Droplets -->
      <circle cx="160" cy="120" r="6" fill="#34d399" filter="url(#glowGreen)"/>
      <circle cx="180" cy="110" r="8" fill="#10b981" filter="url(#glowGreen)"/>
      <circle cx="210" cy="95" r="10" fill="#34d399" filter="url(#glowGreen)"/>
      <path d="M 150 130 Q 220 90 290 140" fill="none" stroke="#34d399" stroke-width="3" stroke-dasharray="4,4"/>

      <!-- Fungal Spore Vents on Back -->
      <polygon points="50,130 30,100 45,95 65,120" fill="#065f46" stroke="#10b981"/>
      <ellipse cx="37" cy="98" rx="8" ry="4" fill="#a7f3d0" filter="url(#glowGreen)"/>
      <polygon points="70,120 60,85 75,80 85,115" fill="#065f46" stroke="#10b981"/>
      <ellipse cx="68" cy="83" rx="7" ry="4" fill="#a7f3d0" filter="url(#glowGreen)"/>
    </g>

    <!-- Specs Panels -->
    <g transform="translate(560, 130)">
      <rect x="0" y="0" width="600" height="480" rx="8" fill="#0f172a" stroke="#334155" stroke-width="1.5"/>
      <text x="24" y="32" fill="#10b981" font-size="16" font-weight="800">SPITTER COMBAT & TACTICAL ANALYSIS</text>

      <g transform="translate(24, 60)">
        <rect x="0" y="0" width="265" height="180" rx="6" fill="#1e293b" stroke="#334155"/>
        <text x="16" y="24" fill="#38bdf8" font-size="13" font-weight="700">PROJECTILE: BILE GLOB</text>
        <text x="16" y="48" fill="#e2e8f0" font-size="11">• Launch Velocity: 85 studs/sec</text>
        <text x="16" y="68" fill="#e2e8f0" font-size="11">• Impact Damage: 35 Direct DMG</text>
        <text x="16" y="88" fill="#e2e8f0" font-size="11">• Splatter Radius: 12 Stud AoE Pool</text>
        <text x="16" y="108" fill="#e2e8f0" font-size="11">• Pool Damage: 6 DMG/sec (lasts 15s)</text>
        <text x="16" y="128" fill="#e2e8f0" font-size="11">• Status Effect: <tspan fill="#f59e0b">"Corrosive Slime"</tspan></text>
        <text x="16" y="148" fill="#94a3b8" font-size="10.5">Slows survivor sprint by 40%</text>
        <text x="16" y="164" fill="#94a3b8" font-size="10.5">Increases Infection meter +3%/sec</text>

        <rect x="285" y="0" width="265" height="180" rx="6" fill="#1e293b" stroke="#334155"/>
        <text x="301" y="24" fill="#f43f5e" font-size="13" font-weight="700">WEAKPOINT: THROAT SAC</text>
        <text x="301" y="48" fill="#e2e8f0" font-size="11">• Pop Condition: 45 DMG to Throat</text>
        <text x="301" y="68" fill="#e2e8f0" font-size="11">• Catastrophic Rupture:</text>
        <text x="315" y="88" fill="#cbd5e1" font-size="10.5">- Kills Spitter instantly</text>
        <text x="315" y="108" fill="#cbd5e1" font-size="10.5">- Deals 80 AoE DMG to nearby zombies!</text>
        <text x="315" y="128" fill="#cbd5e1" font-size="10.5">- Cleanses room if shot with incendiary</text>
        <text x="301" y="152" fill="#38bdf8" font-size="11">Tactical Tip for Survivors:</text>
        <text x="301" y="168" fill="#94a3b8" font-size="10.5">Use Sniper/Revolver on glowing green throat!</text>
      </g>

      <g transform="translate(24, 260)">
        <text x="0" y="20" fill="#eab308" font-size="13" font-weight="700">AI KITING & RETREAT BEHAVIOR</text>
        <rect x="0" y="32" width="550" height="160" rx="6" fill="#131d2e" stroke="#1e293b"/>
        <text x="16" y="56" fill="#cbd5e1" font-size="11" font-weight="600">
          The Spitter never rushes into melee range unless cornered.
        </text>
        <text x="16" y="76" fill="#94a3b8" font-size="11">
          1. Keeps an optimal standoff distance of 30–50 studs behind horde lines.
        </text>
        <text x="16" y="96" fill="#94a3b8" font-size="11">
          2. If a survivor closes within 18 studs, Spitter emits a blinding Spore Cloud (Smoke particle) and flees backwards.
        </text>
        <text x="16" y="116" fill="#94a3b8" font-size="11">
          3. Spore Cloud forces survivors wearing Gas Masks to deplete 10% filter durability. Unmasked survivors cough uncontrollably (1.5s stun).
        </text>
        <text x="16" y="142" fill="#38bdf8" font-size="11">
          Audio SFX: Guttural clicking, bubbling acid regurgitation, sharp hiss on discharge.
        </text>
      </g>
    </g>
  </svg>
  `;

  return header + content;
}

// 3. MODEL BLOATER CYST BOMB
function generateBloaterSvg() {
  const header = createSvgHeader(
    'MODEL BLUEPRINT: BLOATER CYST BOMB (SUICIDE HAZARD)',
    'Roblox Rig: Custom Chunky Rig · Bounding Box: 5.5 x 5.2 x 5.5 Studs · ServerStorage.ParasiteNPCs.Bloater',
    [
      { text: 'Tier 2 · Explosive AoE', color: '#f59e0b' },
      { text: 'HP: 90 (Fragile)', color: '#38bdf8' },
      { text: 'Blast Radius: 24 Studs', color: '#ef4444' },
      { text: 'Detonation DMG: 85 + 40% Infection', color: '#ec4899' },
      { text: 'Spawn: Larval Parasite Swarm', color: '#a855f7' }
    ]
  );

  const content = `
    <!-- Floor & Stud Grid Scale -->
    <ellipse cx="280" cy="540" rx="160" ry="35" fill="#000000" opacity="0.6"/>
    <ellipse cx="280" cy="540" rx="140" ry="28" fill="url(#podiumGrad)" stroke="#f59e0b" stroke-width="1.5" stroke-dasharray="6,4"/>
    
    <!-- Stud Height Ruler -->
    <g transform="translate(60, 200)">
      <line x1="0" y1="340" x2="0" y2="0" stroke="#475569" stroke-width="2"/>
      <text x="-15" y="-10" fill="#94a3b8" font-size="11" font-weight="700">STUDS</text>
      ${[0, 1, 2, 3, 4, 5, 6].map(i => `
        <line x1="-5" y1="${340 - i * 55}" x2="5" y2="${340 - i * 55}" stroke="#64748b" stroke-width="1.5"/>
        <text x="-18" y="${340 - i * 55 + 4}" fill="#64748b" font-size="11" text-anchor="end">${i}</text>
      `).join('')}
    </g>

    <!-- Isometric Bloater Diagram -->
    <g id="bloater-character" transform="translate(180, 130)">
      <!-- Tiny Stumpy Legs struggling under weight -->
      <polygon points="70,360 90,345 85,410 65,420" fill="#1e293b" stroke="#0f172a"/>
      <polygon points="140,360 160,345 155,410 135,420" fill="#1e293b" stroke="#0f172a"/>

      <!-- Massive Spherical Bloated Body -->
      <ellipse cx="115" cy="240" rx="95" ry="105" fill="#78350f" stroke="#451a03" stroke-width="2"/>
      
      <!-- Glowing Orange Parasite Cysts & Blisters -->
      <circle cx="80" cy="200" r="28" fill="#f59e0b" filter="url(#glowAmber)" opacity="0.9"/>
      <circle cx="85" cy="195" r="18" fill="#fef08a"/>
      <circle cx="145" cy="180" r="34" fill="#ea580c" filter="url(#glowAmber)" opacity="0.95"/>
      <circle cx="150" cy="175" r="22" fill="#fed7aa"/>
      <circle cx="120" cy="270" r="38" fill="#d97706" filter="url(#glowAmber)" opacity="0.9"/>
      <circle cx="65" cy="265" r="22" fill="#f59e0b"/>
      <circle cx="165" cy="255" r="25" fill="#f97316"/>

      <!-- Sunken Horrified Face barely visible at top -->
      <polygon points="105,115 130,105 130,140 105,150" fill="#475569" stroke="#1e293b"/>
      <circle cx="112" cy="128" r="4" fill="#fef08a" filter="url(#glowAmber)"/>
      <circle cx="124" cy="125" r="4" fill="#fef08a" filter="url(#glowAmber)"/>
      <path d="M 110 142 Q 118 148 126 142" stroke="#0f172a" stroke-width="2" fill="none"/>

      <!-- Rupture Warning Aura -->
      <circle cx="115" cy="240" r="120" fill="none" stroke="#f59e0b" stroke-width="1.5" stroke-dasharray="8,6" opacity="0.7"/>
      <text x="115" y="100" fill="#f59e0b" font-size="11" font-weight="bold" text-anchor="middle">CRITICAL PRESSURE</text>
    </g>

    <!-- Technical Analysis Panel -->
    <g transform="translate(560, 130)">
      <rect x="0" y="0" width="600" height="480" rx="8" fill="#0f172a" stroke="#334155" stroke-width="1.5"/>
      <text x="24" y="32" fill="#f59e0b" font-size="16" font-weight="800">EXPLOSIVE MECHANICS & CHAIN REACTIONS</text>

      <g transform="translate(24, 60)">
        <rect x="0" y="0" width="550" height="150" rx="6" fill="#1e293b" stroke="#334155"/>
        <text x="18" y="24" fill="#f8fafc" font-size="13" font-weight="700">DETONATION TRIGGER LOGIC</text>
        <text x="18" y="48" fill="#cbd5e1" font-size="11">
          • <tspan fill="#38bdf8" font-weight="600">Proximity Trigger:</tspan> Detonates after a 1.2s audible swelling whistle when within 8 studs of survivor.
        </text>
        <text x="18" y="70" fill="#cbd5e1" font-size="11">
          • <tspan fill="#f59e0b" font-weight="600">Bullet Rupture:</tspan> Shooting any cyst detonates it prematurely. Kills all common zombies within 18 studs!
        </text>
        <text x="18" y="92" fill="#cbd5e1" font-size="11">
          • <tspan fill="#10b981" font-weight="600">Defuse Method (Cryo / Headshot Kill):</tspan> If killed via Headshot or Cryo Freeze, cysts collapse WITHOUT exploding!
        </text>
        <text x="18" y="114" fill="#cbd5e1" font-size="11">
          • <tspan fill="#ef4444" font-weight="600">Chain Reaction:</tspan> One exploding Bloater triggers nearby Bloaters, creating catastrophic domino clearance.
        </text>
      </g>

      <g transform="translate(24, 230)">
        <rect x="0" y="0" width="550" height="195" rx="6" fill="#131d2e" stroke="#1e293b"/>
        <text x="18" y="26" fill="#ec4899" font-size="13" font-weight="700">POST-BLAST HAZARD: PARASITE MAGGOTS (SWARM)</text>
        <text x="18" y="52" fill="#cbd5e1" font-size="11">
          Upon explosion, the Bloater leaves behind:
        </text>
        <text x="18" y="74" fill="#94a3b8" font-size="11">
          1. <tspan fill="#f59e0b">Sticky Slime Puddle (16 stud diameter):</tspan> Lasts 20 seconds. Players walking through suffer -50% walkspeed.
        </text>
        <text x="18" y="96" fill="#94a3b8" font-size="11">
          2. <tspan fill="#a855f7">4–6 Parasite Larvae (Crawlers):</tspan> Tiny 0.8 stud fast worms (WalkSpeed 20).
        </text>
        <text x="18" y="118" fill="#94a3b8" font-size="11">
          - They jump onto survivor legs, dealing 3 DMG/s and accelerating Infection.
        </text>
        <text x="18" y="140" fill="#94a3b8" font-size="11">
          - Survivor must press [SPACE / Jump x2] or have teammate melee them off.
        </text>
        <text x="18" y="168" fill="#38bdf8" font-size="11">
          Vanguard Shield Counter: Vanguard's Riot Shield completely blocks forward blast wave!
        </text>
      </g>
    </g>
  </svg>
  `;

  return header + content;
}

// 4. MODEL CHITIN BRUTE
function generateBruteSvg() {
  const header = createSvgHeader(
    'MODEL BLUEPRINT: CHITIN BRUTE (MINI-BOSS TANK)',
    'Roblox Rig: R15 Custom Giant Rig · Bounding Box: 6.8 x 9.5 x 4.8 Studs · ServerStorage.ParasiteNPCs.Brute',
    [
      { text: 'Tier 4 · Elite Mini-Boss', color: '#ef4444' },
      { text: 'HP: 1,800', color: '#38bdf8' },
      { text: 'Armor: 70% Damage Reduction (Front)', color: '#94a3b8' },
      { text: 'Riot Charge: Breaks Barricades', color: '#f59e0b' },
      { text: 'Weakpoint: Dorsal Parasite Spine', color: '#10b981' }
    ]
  );

  const content = `
    <!-- Floor & Stud Grid Scale -->
    <ellipse cx="280" cy="540" rx="180" ry="40" fill="#000000" opacity="0.6"/>
    <ellipse cx="280" cy="540" rx="150" ry="32" fill="url(#podiumGrad)" stroke="#ef4444" stroke-width="2" stroke-dasharray="6,4"/>
    
    <!-- Stud Height Ruler -->
    <g transform="translate(45, 120)">
      <line x1="0" y1="420" x2="0" y2="0" stroke="#475569" stroke-width="2"/>
      <text x="-15" y="-10" fill="#94a3b8" font-size="11" font-weight="700">STUDS</text>
      ${[0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10].map(i => `
        <line x1="-5" y1="${420 - i * 42}" x2="5" y2="${420 - i * 42}" stroke="#64748b" stroke-width="1.5"/>
        <text x="-18" y="${420 - i * 42 + 4}" fill="#64748b" font-size="10" text-anchor="end">${i}</text>
      `).join('')}
    </g>

    <!-- Isometric Chitin Brute Diagram -->
    <g id="brute-character" transform="translate(160, 80)">
      <!-- Massive Legs with Chitin Greaves -->
      <polygon points="60,340 100,310 90,450 50,470" fill="#1e293b" stroke="#0f172a" stroke-width="2"/>
      <polygon points="160,330 200,300 190,440 150,460" fill="#0f172a" stroke="#000000" stroke-width="2"/>
      <polygon points="50,430 70,390 100,410 80,450" fill="#334155" stroke="#0f172a"/>

      <!-- Colossal Upper Torso Encased in Chitin Plates -->
      <polygon points="120,160 230,110 210,310 100,360" fill="#18181b" stroke="#09090b" stroke-width="2.5"/>
      <polygon points="120,160 30,110 30,310 100,360" fill="#27272a" stroke="#09090b" stroke-width="2.5"/>
      <!-- Interlocking Armor Shell Ribs -->
      <path d="M 60 160 L 120 190 L 190 150" stroke="#52525b" stroke-width="5" fill="none"/>
      <path d="M 50 210 L 115 240 L 195 200" stroke="#52525b" stroke-width="5" fill="none"/>
      <path d="M 55 260 L 110 290 L 185 250" stroke="#52525b" stroke-width="5" fill="none"/>

      <!-- Left Arm: Gigantic Mutated Bone-Blade Club -->
      <polygon points="10,130 -30,180 -50,340 0,380" fill="#09090b" stroke="#000000" stroke-width="2"/>
      <path d="M -50 340 L -70 420 L -20 460 L 0 380 Z" fill="#71717a" stroke="#ef4444" stroke-width="2"/>
      <path d="M -70 420 L -90 470 L -40 460 Z" fill="#dc2626" filter="url(#glowRed)"/>

      <!-- Right Arm: Heavy Grapple Fist -->
      <polygon points="230,120 280,160 270,320 220,300" fill="#27272a" stroke="#09090b"/>
      <polygon points="270,320 300,380 250,400 220,340" fill="#3f3f46" stroke="#18181b"/>

      <!-- Armored Masked Head with Glowing Red Sensor Slits -->
      <polygon points="120,90 160,70 160,130 120,150" fill="#18181b" stroke="#000000" stroke-width="2"/>
      <polygon points="120,90 80,70 80,130 120,150" fill="#27272a" stroke="#000000" stroke-width="2"/>
      <line x1="95" y1="105" x2="115" y2="115" stroke="#ef4444" stroke-width="4" filter="url(#glowRed)"/>
      <line x1="125" y1="115" x2="145" y2="105" stroke="#ef4444" stroke-width="4" filter="url(#glowRed)"/>

      <!-- Weakpoint Glow on Dorsal Spine (Back View Marker) -->
      <circle cx="160" cy="180" r="14" fill="#10b981" filter="url(#glowGreen)" opacity="0.9"/>
      <text x="160" y="184" fill="#ffffff" font-size="9" font-weight="bold" text-anchor="middle">SPINE</text>
    </g>

    <!-- Specs Panels -->
    <g transform="translate(560, 110)">
      <rect x="0" y="0" width="600" height="500" rx="8" fill="#0f172a" stroke="#334155" stroke-width="1.5"/>
      <text x="24" y="32" fill="#ef4444" font-size="16" font-weight="800">BRUTE TACTICAL BOSS PROTOCOL</text>

      <g transform="translate(24, 55)">
        <rect x="0" y="0" width="550" height="180" rx="6" fill="#1e293b" stroke="#334155"/>
        <text x="18" y="24" fill="#38bdf8" font-size="13" font-weight="700">SPECIAL ATTACKS & BEHAVIORS</text>
        
        <text x="18" y="50" fill="#f8fafc" font-size="11" font-weight="600">1. Ground Slam (Cooldown: 12s):</text>
        <text x="18" y="68" fill="#94a3b8" font-size="10.5">Smashes blade arm into concrete. Deals 50 DMG in 15 stud radius + stuns for 2s. Destroys wood barricades in 1 hit.</text>

        <text x="18" y="92" fill="#f8fafc" font-size="11" font-weight="600">2. Riot Charge (Cooldown: 18s):</text>
        <text x="18" y="110" fill="#94a3b8" font-size="10.5">Roars for 1.5s, then sprints at 35 WalkSpeed in a straight line. Knocks survivors 30 studs into walls (70 DMG).</text>

        <text x="18" y="134" fill="#f8fafc" font-size="11" font-weight="600">3. Berserk Phase (Triggered below 30% HP):</text>
        <text x="18" y="152" fill="#ef4444" font-size="10.5">Sheds outer shell (+40% Speed, loses 70% armor reduction). Attack animations become 25% faster!</text>
      </g>

      <g transform="translate(24, 255)">
        <rect x="0" y="0" width="550" height="215" rx="6" fill="#131d2e" stroke="#1e293b"/>
        <text x="18" y="26" fill="#10b981" font-size="13" font-weight="700">CO-OP SURVIVAL COUNTER-TACTICS</text>
        
        <text x="18" y="52" fill="#cbd5e1" font-size="11">• <tspan fill="#38bdf8">Kiting & Flanking:</tspan> Vanguard draws aggro with Riot Shield / Flare while Recon shoots the green dorsal spine from behind (3.0x Damage).</text>
        <text x="18" y="80" fill="#cbd5e1" font-size="11">• <tspan fill="#f59e0b">Molotov / Flamethrower Softening:</tspan> Burning the Brute causes its chitin shell to crack, reducing frontal resistance from 70% to 20% for 8 seconds.</text>
        <text x="18" y="108" fill="#cbd5e1" font-size="11">• <tspan fill="#ec4899">Charge Baited into Columns:</tspan> If the Brute charges into heavy reinforced steel pillars, it gets dazed for 4.5 seconds!</text>
        <text x="18" y="136" fill="#cbd5e1" font-size="11">• <tspan fill="#a855f7">Loot Reward on Death:</tspan> Drops Tier 3 Weapons (Assault Rifle, Flamethrower Fuel) + 3x Medical Antidote Injectors + 200 Bio-Credits.</text>
      </g>
    </g>
  </svg>
  `;

  return header + content;
}

// 5. MODEL HIVE QUEEN
function generateQueenSvg() {
  const header = createSvgHeader(
    'MODEL BLUEPRINT: THE HIVE QUEEN / MOTHER PARASITE (RAID BOSS)',
    'Roblox Rig: Multi-Part Boss Rig (18 Motor6D Tendrils) · Bounding Box: 22 x 18 x 20 Studs · ServerStorage.ParasiteBosses.HiveQueen',
    [
      { text: 'Final Sector 07 Raid Boss', color: '#ec4899' },
      { text: 'HP: 12,000 (Scales with Party)', color: '#38bdf8' },
      { text: 'Phases: 3 Distinct Combat Phases', color: '#f59e0b' },
      { text: 'Bio-Egg Clusters: Periodic Hatching', color: '#10b981' },
      { text: 'Lethal Spore Super-Nova', color: '#ef4444' }
    ]
  );

  const content = `
    <!-- Floor & Stud Grid Scale -->
    <ellipse cx="280" cy="540" rx="190" ry="42" fill="#000000" opacity="0.6"/>
    <ellipse cx="280" cy="540" rx="160" ry="34" fill="url(#podiumGrad)" stroke="#ec4899" stroke-width="2" stroke-dasharray="8,4"/>
    
    <!-- Stud Height Ruler -->
    <g transform="translate(40, 100)">
      <line x1="0" y1="440" x2="0" y2="0" stroke="#475569" stroke-width="2"/>
      <text x="-15" y="-10" fill="#94a3b8" font-size="11" font-weight="700">STUDS</text>
      ${[0, 2, 4, 6, 8, 10, 12, 14, 16, 18].map((v, i) => `
        <line x1="-5" y1="${440 - i * 48}" x2="5" y2="${440 - i * 48}" stroke="#64748b" stroke-width="1.5"/>
        <text x="-18" y="${440 - i * 48 + 4}" fill="#64748b" font-size="10" text-anchor="end">${v}</text>
      `).join('')}
    </g>

    <!-- Giant Hive Queen Structure Diagram -->
    <g id="queen-boss" transform="translate(140, 90)">
      <!-- Massive Tendril Roots anchored to ground -->
      <path d="M 140 380 Q 80 430 40 480 Q 70 490 120 440" fill="#3b0764" stroke="#7e22ce" stroke-width="2"/>
      <path d="M 180 380 Q 240 430 280 480 Q 250 490 200 440" fill="#3b0764" stroke="#7e22ce" stroke-width="2"/>
      <path d="M 160 380 Q 160 450 160 500" stroke="#581c87" stroke-width="12" stroke-linecap="round"/>

      <!-- Giant Central Bioluminescent Crimson Egg Sac -->
      <ellipse cx="160" cy="270" rx="90" ry="110" fill="#831843" stroke="#be185d" stroke-width="3"/>
      <ellipse cx="160" cy="270" rx="75" ry="90" fill="#db2777" filter="url(#glowRed)" opacity="0.85"/>
      <ellipse cx="165" cy="250" rx="45" ry="55" fill="#f472b6" opacity="0.9"/>
      
      <!-- Veins & Incubating Larvae Silhouettes inside sac -->
      <circle cx="140" cy="240" r="12" fill="#500724" opacity="0.7"/>
      <circle cx="175" cy="280" r="16" fill="#500724" opacity="0.7"/>
      <circle cx="150" cy="310" r="14" fill="#500724" opacity="0.7"/>

      <!-- Upper Queen Torso & Mandible Crown -->
      <polygon points="160,110 220,70 230,170 160,200" fill="#2e1065" stroke="#1e1b4b" stroke-width="2"/>
      <polygon points="160,110 100,70 90,170 160,200" fill="#3b0764" stroke="#1e1b4b" stroke-width="2"/>
      <!-- Serrated Horns / Mandibles -->
      <path d="M 100 70 L 60 20 L 90 40 Z" fill="#701a75" stroke="#ec4899" stroke-width="2"/>
      <path d="M 220 70 L 260 20 L 230 40 Z" fill="#701a75" stroke="#ec4899" stroke-width="2"/>
      <path d="M 160 50 L 160 -10 L 170 30 Z" fill="#a21caf" stroke="#f472b6" stroke-width="2"/>

      <!-- Glowing Multiple Queen Eyes -->
      <circle cx="130" cy="95" r="5" fill="#f43f5e" filter="url(#glowRed)"/>
      <circle cx="145" cy="100" r="6" fill="#f43f5e" filter="url(#glowRed)"/>
      <circle cx="160" cy="102" r="7" fill="#fb7185" filter="url(#glowRed)"/>
      <circle cx="175" cy="100" r="6" fill="#f43f5e" filter="url(#glowRed)"/>
      <circle cx="190" cy="95" r="5" fill="#f43f5e" filter="url(#glowRed)"/>

      <!-- Ceiling Anchoring Vines -->
      <path d="M 100 40 Q 50 -20 20 -50" stroke="#7e22ce" stroke-width="6" fill="none"/>
      <path d="M 220 40 Q 270 -20 300 -50" stroke="#7e22ce" stroke-width="6" fill="none"/>
    </g>

    <!-- Boss Encounter Blueprint Panels -->
    <g transform="translate(560, 110)">
      <rect x="0" y="0" width="600" height="500" rx="8" fill="#0f172a" stroke="#334155" stroke-width="1.5"/>
      <text x="24" y="32" fill="#ec4899" font-size="16" font-weight="800">QUEEN 3-PHASE RAID MECHANICS</text>

      <g transform="translate(24, 55)">
        <rect x="0" y="0" width="550" height="130" rx="6" fill="#1e293b" stroke="#334155"/>
        <text x="18" y="24" fill="#38bdf8" font-size="12.5" font-weight="700">PHASE 1: INCUBATION (100% – 70% HP)</text>
        <text x="18" y="46" fill="#cbd5e1" font-size="11">• Queen remains anchored in center of bio-chamber.</text>
        <text x="18" y="66" fill="#cbd5e1" font-size="11">• Slams ground with 4 ceiling tentacles creating shockwaves (Jump over to dodge).</text>
        <text x="18" y="86" fill="#cbd5e1" font-size="11">• Spawns 8 Infected Drones every 25 seconds via egg sac rupture.</text>
        <text x="18" y="108" fill="#f59e0b" font-size="10.5">Objective: Destroy 4 Tendril Anchors with High-Explosives or Heavy Fire.</text>
      </g>

      <g transform="translate(24, 195)">
        <rect x="0" y="0" width="550" height="130" rx="6" fill="#1e293b" stroke="#334155"/>
        <text x="18" y="24" fill="#f59e0b" font-size="12.5" font-weight="700">PHASE 2: TOXIC SPORE SUPER-NOVA (70% – 30% HP)</text>
        <text x="18" y="46" fill="#cbd5e1" font-size="11">• Facility emergency sirens blare; room fills with dense green parasite spores.</text>
        <text x="18" y="66" fill="#cbd5e1" font-size="11">• Survivor Gas Mask filters decay at 2x rate. Engineer must activate 2 UV Exhaust Fans.</text>
        <text x="18" y="86" fill="#cbd5e1" font-size="11">• Queen shoots 3 tracking Acid Bile Mortars targeting stationary players.</text>
        <text x="18" y="108" fill="#10b981" font-size="10.5">Objective: Power up UV spotlights to expose Queen's glowing core for 4.0x Critical Burst.</text>
      </g>

      <g transform="translate(24, 335)">
        <rect x="0" y="0" width="550" height="145" rx="6" fill="#2d0612" stroke="#e11d48"/>
        <text x="18" y="24" fill="#f43f5e" font-size="12.5" font-weight="700">PHASE 3: ENRAGED DETACHMENT (30% – 0% HP)</text>
        <text x="18" y="46" fill="#fecdd3" font-size="11">• Queen rips free from ceiling and crawls aggressively on floor (WalkSpeed 24)!</text>
        <text x="18" y="66" fill="#fecdd3" font-size="11">• Frenzied sweeping tail attacks, constantly spewing corrosive trail behind her.</text>
        <text x="18" y="86" fill="#fecdd3" font-size="11">• Constant screen shake, heartbeat audio thumping at 140 BPM.</text>
        <text x="18" y="108" fill="#fbbf24" font-size="10.5">Enrage Timer: 90 Seconds to kill before bio-chamber self-destruct quarantine protocol triggers!</text>
        <text x="18" y="128" fill="#38bdf8" font-size="10.5">Victory Reward: "Apex Genetic Antigen" + Helicopter Extraction Unlocked.</text>
      </g>
    </g>
  </svg>
  `;

  return header + content;
}

// 6. FACILITY MAP BLUEPRINT SVG
function generateMapSvg() {
  return `
<svg xmlns="http://www.w3.org/2000/svg" width="1200" height="750" viewBox="0 0 1200 750" font-family="Segoe UI, Inter, monospace, sans-serif">
  <defs>
    <linearGradient id="blueprintBg" x1="0" y1="0" x2="0" y2="1">
      <stop offset="0%" stop-color="#051024"/>
      <stop offset="100%" stop-color="#0a1d3d"/>
    </linearGradient>
    <pattern id="cadGrid" width="40" height="40" patternUnits="userSpaceOnUse">
      <path d="M 40 0 L 0 0 0 40" fill="none" stroke="#1e3a8a" stroke-width="0.8" opacity="0.5"/>
      <circle cx="40" cy="40" r="1.5" fill="#3b82f6" opacity="0.6"/>
    </pattern>
  </defs>

  <rect width="100%" height="100%" fill="url(#blueprintBg)"/>
  <rect width="100%" height="100%" fill="url(#cadGrid)"/>

  <!-- Blueprint Header -->
  <text x="40" y="45" fill="#60a5fa" font-size="22" font-weight="800" letter-spacing="1.5">SECTOR 07: QUARANTINE FACILITY // TACTICAL MAP BLUEPRINT</text>
  <text x="40" y="68" fill="#93c5fd" font-size="13">Architectural Layout &amp; Hazard Containment Zones · Dimensions: 450 x 300 Studs</text>

  <!-- Zone 1: Safe Room / Surface Extraction -->
  <g transform="translate(60, 100)">
    <rect x="0" y="0" width="220" height="160" rx="4" fill="#0f2942" stroke="#38bdf8" stroke-width="2"/>
    <text x="15" y="28" fill="#38bdf8" font-size="13" font-weight="700">ZONE 1: SURFACE EXTRACTION</text>
    <text x="15" y="48" fill="#bae6fd" font-size="10.5">• Helipad Evac Point</text>
    <text x="15" y="65" fill="#bae6fd" font-size="10.5">• Armory Vendor &amp; Ammo Crate</text>
    <text x="15" y="82" fill="#bae6fd" font-size="10.5">• Security Air-Lock Door [01]</text>
    <text x="15" y="100" fill="#bae6fd" font-size="10.5">• Safe Zone (No Spores / 0% Infec)</text>
    <rect x="15" y="118" width="190" height="26" rx="4" fill="#0369a1"/>
    <text x="110" y="135" fill="#ffffff" font-size="11" font-weight="bold" text-anchor="middle">SPAWN &amp; PREPARATION</text>
  </g>

  <!-- Corridor 1 -->
  <rect x="280" y="165" width="80" height="30" fill="#1e3a5f" stroke="#60a5fa" stroke-width="1.5" stroke-dasharray="4,4"/>
  <text x="320" y="184" fill="#93c5fd" font-size="10" text-anchor="middle">Air-Lock 01</text>

  <!-- Zone 2: Medical & Cryo Research Wing -->
  <g transform="translate(360, 100)">
    <rect x="0" y="0" width="280" height="240" rx="4" fill="#064e3b" fill-opacity="0.25" stroke="#10b981" stroke-width="2"/>
    <text x="15" y="28" fill="#10b981" font-size="13" font-weight="700">ZONE 2: MEDICAL &amp; RESEARCH WING</text>
    <text x="15" y="48" fill="#a7f3d0" font-size="10.5">• Contaminated Labs (Tier 1 Spores)</text>
    <text x="15" y="66" fill="#a7f3d0" font-size="10.5">• Objective: Find 3 Research Keycards</text>
    <text x="15" y="84" fill="#a7f3d0" font-size="10.5">• Loot: Medkits, Antidote Injectors</text>
    <text x="15" y="102" fill="#a7f3d0" font-size="10.5">• Enemy Spawns: Infected Drones, Spitters</text>
    
    <!-- Sub-room Cryo Chamber -->
    <rect x="15" y="125" width="120" height="95" rx="3" fill="#042f2e" stroke="#14b8a6"/>
    <text x="25" y="148" fill="#5eead4" font-size="11" font-weight="bold">CRYO STORAGE</text>
    <text x="25" y="168" fill="#99f6e4" font-size="9.5">Cryo-Gun Weapon</text>
    <text x="25" y="184" fill="#99f6e4" font-size="9.5">Sample Caches</text>
  </g>

  <!-- Vertical Shaft to Underground -->
  <rect x="475" y="340" width="50" height="70" fill="#450a0a" fill-opacity="0.3" stroke="#f43f5e" stroke-width="1.5"/>
  <text x="500" y="380" fill="#fda4af" font-size="10" text-anchor="middle">ELEVATOR SHAFT</text>

  <!-- Zone 3: Industrial Sub-Level & Generators -->
  <g transform="translate(100, 410)">
    <rect x="0" y="0" width="375" height="280" rx="4" fill="#78350f" fill-opacity="0.2" stroke="#f59e0b" stroke-width="2"/>
    <text x="15" y="28" fill="#f59e0b" font-size="13" font-weight="700">ZONE 3: SUB-LEVEL GENERATORS // MAINTENANCE</text>
    <text x="15" y="50" fill="#fde68a" font-size="10.5">• Dark Area (Requires Tactical Flashlight / Night Vision)</text>
    <text x="15" y="68" fill="#fde68a" font-size="10.5">• Objective: Restore 2 Diesel Generators to power UV Grid</text>
    <text x="15" y="86" fill="#fde68a" font-size="10.5">• Enemy Spawns: Bloaters, Stalkers on Ceiling Vents</text>
    <text x="15" y="104" fill="#fde68a" font-size="10.5">• Choke Points: Narrow Catwalks &amp; Steam Pipes</text>

    <!-- Generator Units -->
    <rect x="25" y="130" width="140" height="60" rx="4" fill="#451a03" stroke="#d97706"/>
    <text x="95" y="155" fill="#fef3c7" font-size="11" font-weight="bold" text-anchor="middle">GENSET A [OFFLINE]</text>
    <text x="95" y="172" fill="#fcd34d" font-size="9" text-anchor="middle">Needs 2 Fuel Cans</text>

    <rect x="200" y="130" width="140" height="60" rx="4" fill="#451a03" stroke="#d97706"/>
    <text x="270" y="155" fill="#fef3c7" font-size="11" font-weight="bold" text-anchor="middle">GENSET B [OFFLINE]</text>
    <text x="270" y="172" fill="#fcd34d" font-size="9" text-anchor="middle">Needs Wire Repair</text>

    <rect x="25" y="210" width="315" height="45" rx="4" fill="#1e1b4b" stroke="#6366f1"/>
    <text x="182" y="238" fill="#e0e7ff" font-size="11" font-weight="bold" text-anchor="middle">UV DEFENSE TURRETS (ACTIVATED POST-GEN)</text>
  </g>

  <!-- Blast Door Corridor -->
  <rect x="475" y="530" width="175" height="40" fill="#2e1065" stroke="#a855f7" stroke-width="2"/>
  <text x="562" y="555" fill="#e9d5ff" font-size="11" font-weight="bold" text-anchor="middle">BLAST GATE [ALPHA-07]</text>

  <!-- Zone 4: The Hive Core (Boss Chamber) -->
  <g transform="translate(650, 260)">
    <rect x="0" y="0" width="490" height="430" rx="8" fill="#4c0519" fill-opacity="0.3" stroke="#ef4444" stroke-width="3"/>
    <text x="25" y="35" fill="#ef4444" font-size="16" font-weight="800">ZONE 4: THE HIVE CORE // MOTHER PARASITE LAIR</text>
    <text x="25" y="58" fill="#fca5a5" font-size="11">• Maximum Biohazard Level (Gas Mask MANDATORY)</text>
    <text x="25" y="76" fill="#fca5a5" font-size="11">• Arena Circumference: 160 Studs Diameter</text>
    <text x="25" y="94" fill="#fca5a5" font-size="11">• 4 High-Ground Metal Catwalks with Mountable Heavy MGs</text>

    <!-- Center Boss Spire -->
    <ellipse cx="245" cy="240" rx="80" ry="70" fill="#881337" stroke="#fb7185" stroke-width="2"/>
    <ellipse cx="245" cy="240" rx="50" ry="45" fill="#e11d48" opacity="0.9"/>
    <text x="245" y="244" fill="#ffffff" font-size="13" font-weight="900" text-anchor="middle">HIVE QUEEN</text>

    <!-- 4 UV Floodlight Pillars -->
    <circle cx="120" cy="140" r="14" fill="#0284c7" stroke="#38bdf8" stroke-width="2"/>
    <text x="120" y="144" fill="#ffffff" font-size="9" font-weight="bold" text-anchor="middle">UV-1</text>

    <circle cx="370" cy="140" r="14" fill="#0284c7" stroke="#38bdf8" stroke-width="2"/>
    <text x="370" y="144" fill="#ffffff" font-size="9" font-weight="bold" text-anchor="middle">UV-2</text>

    <circle cx="120" cy="340" r="14" fill="#0284c7" stroke="#38bdf8" stroke-width="2"/>
    <text x="120" y="344" fill="#ffffff" font-size="9" font-weight="bold" text-anchor="middle">UV-3</text>

    <circle cx="370" cy="340" r="14" fill="#0284c7" stroke="#38bdf8" stroke-width="2"/>
    <text x="370" y="344" fill="#ffffff" font-size="9" font-weight="bold" text-anchor="middle">UV-4</text>

    <!-- Exit Route -->
    <rect x="180" y="380" width="130" height="35" rx="4" fill="#059669"/>
    <text x="245" y="402" fill="#ffffff" font-size="11" font-weight="bold" text-anchor="middle">EMERGENCY ESCAPE TUBE</text>
  </g>

  <!-- Legend & Map Scale -->
  <g transform="translate(680, 100)">
    <rect x="0" y="0" width="460" height="135" rx="6" fill="#0f172a" stroke="#334155"/>
    <text x="18" y="24" fill="#f8fafc" font-size="12" font-weight="700">MAP TACTICAL LEGEND</text>
    
    <circle cx="28" cy="48" r="6" fill="#38bdf8"/>
    <text x="44" y="52" fill="#cbd5e1" font-size="10.5">Air-Lock Safe Zone</text>

    <circle cx="180" cy="48" r="6" fill="#10b981"/>
    <text x="196" y="52" fill="#cbd5e1" font-size="10.5">Loot / Keycard Spawn</text>

    <circle cx="330" cy="48" r="6" fill="#f59e0b"/>
    <text x="346" y="52" fill="#cbd5e1" font-size="10.5">Generator Task</text>

    <circle cx="28" cy="85" r="6" fill="#ef4444"/>
    <text x="44" y="89" fill="#cbd5e1" font-size="10.5">High Density Infection</text>

    <circle cx="180" cy="85" r="6" fill="#0284c7"/>
    <text x="196" y="89" fill="#cbd5e1" font-size="10.5">UV Defense Spotlight</text>

    <circle cx="330" cy="85" r="6" fill="#ec4899"/>
    <text x="346" y="89" fill="#cbd5e1" font-size="10.5">Raid Boss Spire</text>

    <line x1="18" y1="112" x2="160" y2="112" stroke="#60a5fa" stroke-width="2"/>
    <text x="170" y="116" fill="#93c5fd" font-size="9.5">Scale: 1 grid square = 40x40 studs</text>
  </g>
</svg>
`;
}

// Generate all files
fs.writeFileSync(path.join(targetDir, 'model-drone.svg'), generateDroneSvg());
fs.writeFileSync(path.join(targetDir, 'model-spitter.svg'), generateSpitterSvg());
fs.writeFileSync(path.join(targetDir, 'model-bloater.svg'), generateBloaterSvg());
fs.writeFileSync(path.join(targetDir, 'model-brute.svg'), generateBruteSvg());
fs.writeFileSync(path.join(targetDir, 'model-queen.svg'), generateQueenSvg());
fs.writeFileSync(path.join(targetDir, 'map-facility-blueprint.svg'), generateMapSvg());

console.log('Successfully generated all 6 technical SVG blueprints in ' + targetDir);

// 7. MODEL STALKER (WALL-CLIMBER)
function generateStalkerSvg() {
  const header = createSvgHeader(
    'MODEL BLUEPRINT: STALKER / WALL-CLIMBER (AMBUSH PREDATOR)',
    'Roblox Rig: Custom Quad/Biped Rig · Bounding Box: 3.5 x 4.8 x 6.2 Studs · ServerStorage.ParasiteNPCs.Stalker',
    [
      { text: 'Tier 3 · Stealth Assassin', color: '#a855f7' },
      { text: 'HP: 240', color: '#38bdf8' },
      { text: 'Ceiling Speed: 28 WalkSpeed', color: '#f59e0b' },
      { text: 'Pounce Attack: 45 DMG + Pin', color: '#ef4444' },
      { text: 'Weakness: UV Light & Flashbangs', color: '#10b981' }
    ]
  );

  const content = `
    <!-- Floor & Stud Grid Scale -->
    <ellipse cx="280" cy="540" rx="160" ry="35" fill="#000000" opacity="0.6"/>
    <ellipse cx="280" cy="540" rx="140" ry="28" fill="url(#podiumGrad)" stroke="#a855f7" stroke-width="1.5" stroke-dasharray="6,4"/>
    
    <!-- Stud Height Ruler -->
    <g transform="translate(60, 200)">
      <line x1="0" y1="340" x2="0" y2="0" stroke="#475569" stroke-width="2"/>
      <text x="-15" y="-10" fill="#94a3b8" font-size="11" font-weight="700">STUDS</text>
      ${[0, 1, 2, 3, 4, 5, 6].map(i => `
        <line x1="-5" y1="${340 - i * 55}" x2="5" y2="${340 - i * 55}" stroke="#64748b" stroke-width="1.5"/>
        <text x="-18" y="${340 - i * 55 + 4}" fill="#64748b" font-size="11" text-anchor="end">${i}</text>
      `).join('')}
    </g>

    <!-- Isometric Stalker Diagram -->
    <g id="stalker-character" transform="translate(160, 140)">
      <!-- Elongated Spidery Forelegs and Scythe Claws -->
      <path d="M 60 300 L 20 340 L 0 460 L -15 470" stroke="#3b0764" stroke-width="8" stroke-linecap="round" fill="none"/>
      <path d="M 220 300 L 260 340 L 280 460 L 295 470" stroke="#3b0764" stroke-width="8" stroke-linecap="round" fill="none"/>
      <path d="M 0 460 L -25 500" stroke="#a855f7" stroke-width="4" stroke-linecap="round"/>
      <path d="M 280 460 L 305 500" stroke="#a855f7" stroke-width="4" stroke-linecap="round"/>

      <!-- Emaciated Low-Profile Torso -->
      <polygon points="140,240 200,210 180,330 110,360" fill="#1e1b4b" stroke="#0f172a" stroke-width="1.5"/>
      <polygon points="140,240 70,210 60,330 110,360" fill="#2e1065" stroke="#0f172a" stroke-width="1.5"/>
      <!-- Exposed Spine with Glowing Bio-luminescent Spines -->
      <path d="M 135 230 L 110 350" stroke="#c084fc" stroke-width="4" stroke-dasharray="8,6" fill="none"/>

      <!-- Arachnid Cluster Eyes on Slender Head -->
      <polygon points="140,160 170,140 160,200 130,220" fill="#1e1b4b" stroke="#0f172a"/>
      <polygon points="140,160 110,140 100,200 130,220" fill="#2e1065" stroke="#0f172a"/>
      <!-- 6 Red Glowing Spider Eyes -->
      <circle cx="125" cy="170" r="3.5" fill="#ef4444" filter="url(#glowRed)"/>
      <circle cx="135" cy="165" r="4.5" fill="#ef4444" filter="url(#glowRed)"/>
      <circle cx="145" cy="170" r="3.5" fill="#ef4444" filter="url(#glowRed)"/>
      <circle cx="128" cy="182" r="3" fill="#ef4444" filter="url(#glowRed)"/>
      <circle cx="142" cy="182" r="3" fill="#ef4444" filter="url(#glowRed)"/>
      <circle cx="135" cy="190" r="2.5" fill="#ef4444" filter="url(#glowRed)"/>

      <!-- Inverted Ceiling Navigation Claws Marker -->
      <path d="M 140 140 Q 140 80 180 50" stroke="#a855f7" stroke-width="3" stroke-dasharray="4,4" fill="none"/>
      <text x="190" y="55" fill="#c084fc" font-size="11" font-weight="bold">VENT ATTACHMENT</text>
    </g>

    <!-- Specs Panels -->
    <g transform="translate(560, 130)">
      <rect x="0" y="0" width="600" height="480" rx="8" fill="#0f172a" stroke="#334155" stroke-width="1.5"/>
      <text x="24" y="32" fill="#a855f7" font-size="16" font-weight="800">STALKER AMBUSH &amp; POUNCE PROTOCOL</text>

      <g transform="translate(24, 60)">
        <rect x="0" y="0" width="550" height="170" rx="6" fill="#1e293b" stroke="#334155"/>
        <text x="18" y="24" fill="#38bdf8" font-size="13" font-weight="700">CEILING CLIMBING &amp; PIN ATTACK</text>
        <text x="18" y="48" fill="#cbd5e1" font-size="11">• <tspan fill="#a855f7" font-weight="600">Wall/Ceiling Raycasting:</tspan> Stalker aligns its UpVector to surface normals, enabling seamless 360° climbing.</text>
        <text x="18" y="74" fill="#cbd5e1" font-size="11">• <tspan fill="#f59e0b" font-weight="600">Ceiling Drop Ambush:</tspan> Waits in dark ceiling recesses. When a survivor walks underneath, it drops with a 45 DMG pounce.</text>
        <text x="18" y="100" fill="#cbd5e1" font-size="11">• <tspan fill="#ef4444" font-weight="600">Pin / Incapacitation:</tspan> Pins solo survivor to floor dealing 12 DMG/sec. Teammates must shoot or shove Stalker off within 4 seconds!</text>
        <text x="18" y="126" fill="#cbd5e1" font-size="11">• <tspan fill="#10b981" font-weight="600">Audio Cue:</tspan> Chittering insectoid clicks, skittering nails on metal vents, quiet intake of breath before dropping.</text>
      </g>

      <g transform="translate(24, 250)">
        <rect x="0" y="0" width="550" height="190" rx="6" fill="#131d2e" stroke="#1e293b"/>
        <text x="18" y="26" fill="#f59e0b" font-size="13" font-weight="700">SURVIVOR TACTICS &amp; COUNTERS</text>
        <text x="18" y="52" fill="#cbd5e1" font-size="11">1. <tspan fill="#38bdf8">Tactical Flashlight / UV Spotlight:</tspan> Shining UV light on a climbing Stalker burns its sensory eyes, causing it to fall from the ceiling and lie stunned for 3 seconds.</text>
        <text x="18" y="86" fill="#cbd5e1" font-size="11">2. <tspan fill="#10b981">Recon Motion Sensor:</tspan> Displays red radar blips on survivor mini-map when Stalker is perched in vents above.</text>
        <text x="18" y="118" fill="#cbd5e1" font-size="11">3. <tspan fill="#ef4444">Shotgun Blast Interruption:</tspan> Blasting the Stalker mid-air during a pounce cancels the tackle and sends it ragdolling.</text>
        <text x="18" y="152" fill="#94a3b8" font-size="10.5">Loot Drop: Night Vision Battery Cells + Syringe Components + High-Grade Tendril Chitin.</text>
      </g>
    </g>
  </svg>
  `;

  return header + content;
}

// 8. SURVIVOR CLASSES
function generateSurvivorsSvg() {
  const header = createSvgHeader(
    'OPERATIONAL ASSET: SURVIVOR CLASS SQUAD LOADOUTS',
    'Roblox R15 Tactical Avatars · 4 Specialized Roles · StarterPlayer.StarterCharacterScripts.ClassController',
    [
      { text: 'Medic · Life Support', color: '#10b981' },
      { text: 'Engineer · Fortification', color: '#f59e0b' },
      { text: 'Vanguard · Pointman Tank', color: '#38bdf8' },
      { text: 'Recon · Marksman Intel', color: '#a855f7' }
    ]
  );

  const content = `
    <!-- Grid of 4 Classes -->
    <g transform="translate(30, 110)">
      <!-- Class 1: Combat Medic -->
      <g transform="translate(0, 0)">
        <rect x="0" y="0" width="265" height="490" rx="8" fill="#0f172a" stroke="#10b981" stroke-width="2"/>
        <rect x="0" y="0" width="265" height="45" rx="8" fill="#064e3b"/>
        <text x="132" y="28" fill="#ffffff" font-size="14" font-weight="800" text-anchor="middle">COMBAT MEDIC</text>
        
        <circle cx="132" cy="110" r="45" fill="#132a1e" stroke="#10b981" stroke-width="2"/>
        <text x="132" y="118" fill="#10b981" font-size="32" font-weight="900" text-anchor="middle">+</text>

        <g transform="translate(18, 175)">
          <text x="0" y="0" fill="#38bdf8" font-size="12" font-weight="700">ACTIVE SKILL [Q]:</text>
          <text x="0" y="18" fill="#f8fafc" font-size="11" font-weight="600">Bio-Antidote Mist</text>
          <text x="0" y="34" fill="#94a3b8" font-size="10">Disperses mist in 12-stud radius. Heals 40 HP &amp; reduces party Infection by -35%.</text>

          <text x="0" y="70" fill="#f59e0b" font-size="12" font-weight="700">PASSIVE PERK:</text>
          <text x="0" y="88" fill="#f8fafc" font-size="11" font-weight="600">Field Resuscitation</text>
          <text x="0" y="104" fill="#94a3b8" font-size="10">Revives downed teammates in 1.8s (vs 5.0s standard). Prevents Infection death.</text>

          <text x="0" y="140" fill="#a855f7" font-size="12" font-weight="700">STARTING LOADOUT:</text>
          <text x="0" y="158" fill="#e2e8f0" font-size="10.5">• MP5-SD Submachine Gun</text>
          <text x="0" y="174" fill="#e2e8f0" font-size="10.5">• Medkit Injector Pistol (Ranged heal)</text>
          <text x="0" y="190" fill="#e2e8f0" font-size="10.5">• 2x Antidote Auto-Injectors</text>
          <text x="0" y="206" fill="#e2e8f0" font-size="10.5">• Mk-IV Tactical Gas Mask</text>

          <rect x="0" y="235" width="229" height="55" rx="4" fill="#131d2e"/>
          <text x="10" y="255" fill="#10b981" font-size="10.5" font-weight="bold">Base HP: 100 · Speed: 16</text>
          <text x="10" y="275" fill="#a7f3d0" font-size="10">Infection Resistance: +30%</text>
        </g>
      </g>

      <!-- Class 2: Field Engineer -->
      <g transform="translate(290, 0)">
        <rect x="0" y="0" width="265" height="490" rx="8" fill="#0f172a" stroke="#f59e0b" stroke-width="2"/>
        <rect x="0" y="0" width="265" height="45" rx="8" fill="#78350f"/>
        <text x="132" y="28" fill="#ffffff" font-size="14" font-weight="800" text-anchor="middle">FIELD ENGINEER</text>

        <circle cx="132" cy="110" r="45" fill="#451a03" stroke="#f59e0b" stroke-width="2"/>
        <text x="132" y="118" fill="#f59e0b" font-size="28" font-weight="900" text-anchor="middle">⚙</text>

        <g transform="translate(18, 175)">
          <text x="0" y="0" fill="#38bdf8" font-size="12" font-weight="700">ACTIVE SKILL [Q]:</text>
          <text x="0" y="18" fill="#f8fafc" font-size="11" font-weight="600">Deployable UV Sentry</text>
          <text x="0" y="34" fill="#94a3b8" font-size="10">Places autonomous turret firing UV pulse beams. Stuns &amp; burns parasites.</text>

          <text x="0" y="70" fill="#f59e0b" font-size="12" font-weight="700">PASSIVE PERK:</text>
          <text x="0" y="88" fill="#f8fafc" font-size="11" font-weight="600">Master Fortifier</text>
          <text x="0" y="104" fill="#94a3b8" font-size="10">Barricades placed have +50% HP. Repairs generators 2x faster.</text>

          <text x="0" y="140" fill="#a855f7" font-size="12" font-weight="700">STARTING LOADOUT:</text>
          <text x="0" y="158" fill="#e2e8f0" font-size="10.5">• Remington 870 Shotgun</text>
          <text x="0" y="174" fill="#e2e8f0" font-size="10.5">• Construction Nailgun (Rapid repair)</text>
          <text x="0" y="190" fill="#e2e8f0" font-size="10.5">• 4x Steel Barricade Planks</text>
          <text x="0" y="206" fill="#e2e8f0" font-size="10.5">• Portable Battery Pack</text>

          <rect x="0" y="235" width="229" height="55" rx="4" fill="#131d2e"/>
          <text x="10" y="255" fill="#f59e0b" font-size="10.5" font-weight="bold">Base HP: 120 · Speed: 15</text>
          <text x="10" y="275" fill="#fde68a" font-size="10">Barricade Reinforce: +50%</text>
        </g>
      </g>

      <!-- Class 3: Heavy Vanguard -->
      <g transform="translate(580, 0)">
        <rect x="0" y="0" width="265" height="490" rx="8" fill="#0f172a" stroke="#38bdf8" stroke-width="2"/>
        <rect x="0" y="0" width="265" height="45" rx="8" fill="#0369a1"/>
        <text x="132" y="28" fill="#ffffff" font-size="14" font-weight="800" text-anchor="middle">HEAVY VANGUARD</text>

        <circle cx="132" cy="110" r="45" fill="#082f49" stroke="#38bdf8" stroke-width="2"/>
        <text x="132" y="118" fill="#38bdf8" font-size="28" font-weight="900" text-anchor="middle">🛡</text>

        <g transform="translate(18, 175)">
          <text x="0" y="0" fill="#38bdf8" font-size="12" font-weight="700">ACTIVE SKILL [Q]:</text>
          <text x="0" y="18" fill="#f8fafc" font-size="11" font-weight="600">Riot Shield Phalanx</text>
          <text x="0" y="34" fill="#94a3b8" font-size="10">Deploys ballistic shield blocking 100% frontal damage &amp; acid projectiles.</text>

          <text x="0" y="70" fill="#f59e0b" font-size="12" font-weight="700">PASSIVE PERK:</text>
          <text x="0" y="88" fill="#f8fafc" font-size="11" font-weight="600">Unstoppable Bulk</text>
          <text x="0" y="104" fill="#94a3b8" font-size="10">Immune to stagger &amp; bloater blast knockback. Melee shoves push 5 enemies.</text>

          <text x="0" y="140" fill="#a855f7" font-size="12" font-weight="700">STARTING LOADOUT:</text>
          <text x="0" y="158" fill="#e2e8f0" font-size="10.5">• Heavy Riot Shield &amp; Baton</text>
          <text x="0" y="174" fill="#e2e8f0" font-size="10.5">• Desert Eagle .50 Pistol</text>
          <text x="0" y="190" fill="#e2e8f0" font-size="10.5">• 2x Incendiary Grenades</text>
          <text x="0" y="206" fill="#e2e8f0" font-size="10.5">• Heavy EOD Kevlar Vest</text>

          <rect x="0" y="235" width="229" height="55" rx="4" fill="#131d2e"/>
          <text x="10" y="255" fill="#38bdf8" font-size="10.5" font-weight="bold">Base HP: 160 · Speed: 14</text>
          <text x="10" y="275" fill="#bae6fd" font-size="10">Damage Resistance: +25%</text>
        </g>
      </g>

      <!-- Class 4: Recon Marksman -->
      <g transform="translate(870, 0)">
        <rect x="0" y="0" width="265" height="490" rx="8" fill="#0f172a" stroke="#a855f7" stroke-width="2"/>
        <rect x="0" y="0" width="265" height="45" rx="8" fill="#581c87"/>
        <text x="132" y="28" fill="#ffffff" font-size="14" font-weight="800" text-anchor="middle">RECON MARKSMAN</text>

        <circle cx="132" cy="110" r="45" fill="#2e1065" stroke="#a855f7" stroke-width="2"/>
        <text x="132" y="118" fill="#a855f7" font-size="28" font-weight="900" text-anchor="middle">🎯</text>

        <g transform="translate(18, 175)">
          <text x="0" y="0" fill="#38bdf8" font-size="12" font-weight="700">ACTIVE SKILL [Q]:</text>
          <text x="0" y="18" fill="#f8fafc" font-size="11" font-weight="600">Sonar Pulse Dart</text>
          <text x="0" y="34" fill="#94a3b8" font-size="10">Reveals all infected positions &amp; weakpoint cysts through walls for 12 seconds.</text>

          <text x="0" y="70" fill="#f59e0b" font-size="12" font-weight="700">PASSIVE PERK:</text>
          <text x="0" y="88" fill="#f8fafc" font-size="11" font-weight="600">Deadly Precision</text>
          <text x="0" y="104" fill="#94a3b8" font-size="10">Weakpoint &amp; Headshot hits deal +50% additional Critical Damage.</text>

          <text x="0" y="140" fill="#a855f7" font-size="12" font-weight="700">STARTING LOADOUT:</text>
          <text x="0" y="158" fill="#e2e8f0" font-size="10.5">• AWP-Bio Precision Rifle</text>
          <text x="0" y="174" fill="#e2e8f0" font-size="10.5">• Silenced Tactical Glock-19</text>
          <text x="0" y="190" fill="#e2e8f0" font-size="10.5">• 2x UV Flares</text>
          <text x="0" y="206" fill="#e2e8f0" font-size="10.5">• Thermal Night-Vision Goggles</text>

          <rect x="0" y="235" width="229" height="55" rx="4" fill="#131d2e"/>
          <text x="10" y="255" fill="#a855f7" font-size="10.5" font-weight="bold">Base HP: 90 · Speed: 18</text>
          <text x="10" y="275" fill="#e9d5ff" font-size="10">Sprint Stamina: +40%</text>
        </g>
      </g>
    </g>
  </svg>
  `;

  return header + content;
}

fs.writeFileSync(path.join(targetDir, 'model-stalker.svg'), generateStalkerSvg());
fs.writeFileSync(path.join(targetDir, 'model-survivors.svg'), generateSurvivorsSvg());
console.log('Successfully generated Stalker and Survivors SVGs.');
