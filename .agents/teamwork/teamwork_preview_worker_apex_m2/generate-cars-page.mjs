import fs from 'node:fs';
import path from 'node:path';

const carPartsPath = path.resolve('projects/apex-drift-gp/data/car-parts.json');
const rawData = fs.readFileSync(carPartsPath, 'utf8');
const data = JSON.parse(rawData);

const svgMap = {
  'solaris_roadster': 'car-01-solaris.svg',
  'baja_dune_buggy': 'car-02-buggy.svg',
  'kyoto_touge_s2000': 'car-03-kyoto.svg',
  'valkyrie_classic_67': 'car-04-valkyrie.svg',
  'glacier_spike': 'car-05-glacier.svg',
  'vulcan_forge': 'car-06-vulcan.svg',
  'cyberpunk_neon_spider': 'car-07-cyber.svg',
  'jungle_viper': 'car-08-jungle.svg',
  'aero_formula_zero': 'car-09-formula.svg',
  'hyperion_astral': 'car-10-hyperion.svg',
};

const carDescriptions = {
  'solaris_roadster': 'Roadster convertible modern entry-level dengan sasis seimbang dan distribusi bobot 50:50. Menampilkan kokpit terbuka luas dengan roll-hoop ganda di belakang sandaran kepala driver seat, visor aerodinamis rendah, serta knalpot nitro ganda terintegrasi. Sangat ramah bagi pembalap pemula untuk mempelajari teknik counter-steering drift.',
  'baja_dune_buggy': 'Buggy tubular off-road dengan roll-cage tubular terekspos tanpa kaca samping maupun atap. Dilengkapi suspensi travel panjang, ban bertapak cangkul kasar, dan skid-plate pelindung bawah. Memiliki traksi mutlak di atas medan lumpur, pasir berpasir, dan genangan air tanpa kehilangan kecepatan.',
  'kyoto_touge_s2000': 'Roadster legendaris terinspirasi tuner JDM dengan mesin putaran tinggi hingga 9,000 RPM. Dirancang spesifik untuk jalanan pegunungan sempit (Touge) dengan ducktail spoiler tajam, splitter serat karbon, dan rasio kemudi ultra-presisi. Mengisi percikan api Tier-2 dan Tier-3 jauh lebih cepat di apeks tikungan tajam.',
  'valkyrie_classic_67': 'Muscle car convertible klasik Amerika bertenaga monster V8 Big Block. Bodi kekar berotot dengan kap mesin berventilasi, bumper krom vintage, dan bobot bodi 1,480 kg yang sangat stabil. Memberikan keunggulan tabrakan masif saat bertarung di tikungan padat tanpa mudah terpelanting oleh rival.',
  'glacier_spike': 'Barchetta aerodinamis bergaya speedster kutub dengan sirip ganda (twin aerodynamic fins) yang membentang di belakang kursi pengemudi. Visor kaca es transparan dengan profil super rendah. Membawa teknologi bilah cengkeram Cryo yang membuatnya 100% kebal terhadap permukaan danau es licin dan jebakan kriogenik lawan.',
  'vulcan_forge': 'Mobil balap track-day ultra-ringan dengan rangka sasis tubular terekspos bergaya Exocet dan Caterham. Tanpa pintu dan tanpa atap, bobotnya terpangkas drastis menjadi hanya 880 kg. Memberikan kelincahan manuver secepat kilat, responsivitas setir instan, dan kontrol udara maksimal saat melompati gundukan trek.',
  'cyberpunk_neon_spider': 'Cruiser futuristik bergaya synthwave cyberpunk dengan kokpit holografis terbuka dan garis bodi poligon tajam. Dilengkapi strip neon cyan menyala di sekujur sasis bawah dan splitter. Dilengkapi reaktor Overclock yang mampu menyerap gelombang EMP musuh dan mengubahnya langsung menjadi segmen Nitro penuh.',
  'jungle_viper': 'Kendaraan 4x4 rally-raid safari lapis baja dengan snorkel ganda, roll-bar pelindung tebal, dan bull-bar depan bertaring. Dirancang khusus untuk menaklukkan rawa belantara dan reruntuhan kuil purba. Bodi baja kokohnya mampu menerobos rintangan batu jatuh dan stalaktit tanpa mengalami penurunan kecepatan.',
  'aero_formula_zero': 'Jet darat single-seater open-wheel dengan kokpit terbuka halo pengaman titanium berstandar kejuaraan Grand Prix dunia. Sayap depan bertingkat dan diffuser belakang raksasa menghasilkan efek ground-effect downforce luar biasa. Semakin kencang mobil melaju, cengkeraman lateral ban semakin merekat kuat ke aspal.',
  'hyperion_astral': 'Hyper-barchetta mitis bermesin turbin plasma ganda. Menghasilkan tenaga dorong supersonik dengan bodi komposit kristal astral dan diffuser bercahaya aurora. Saat memicu dorongan Hyper-Sonic Rush 3-bar, mobil ini menghasilkan gelombang kejut plasma yang mampu menepis rudal pelacak dan jebakan lawan di sekelilingnya.'
};

let html = `<!DOCTYPE html>
<html data-mak-report="document" lang="id">
<head>
  <meta charset="utf-8"/>
  <meta content="width=device-width, initial-scale=1" name="viewport"/>
  <title>Katalog 10 Mobil Tanpa Atap · Apex Drift GP</title>
  <link href="../_shared/report.css" rel="stylesheet"/>
  <link href="../_shared/examples.css" rel="stylesheet"/>
  <script defer="" src="../_shared/report.js"></script>
  
  <style>
    :root {
      --accent-racing: #ef4444;
      --accent-gold: #f59e0b;
      --accent-cyan: #06b6d4;
      --accent-purple: #a855f7;
      --bg-card: rgba(255, 255, 255, 0.04);
      --border-subtle: rgba(255, 255, 255, 0.12);
    }
    .nav-tabs {
      display: flex;
      flex-wrap: wrap;
      gap: 0.6rem;
      margin-bottom: 1.5rem;
      padding-bottom: 1rem;
      border-bottom: 1px solid var(--border-subtle);
    }
    .nav-tab {
      padding: 0.55rem 1rem;
      border-radius: 8px;
      background: rgba(255, 255, 255, 0.05);
      border: 1px solid var(--border-subtle);
      color: #e2e8f0;
      text-decoration: none;
      font-weight: 600;
      font-size: 0.9rem;
      transition: all 0.2s ease;
    }
    .nav-tab:hover {
      background: rgba(239, 68, 68, 0.15);
      border-color: var(--accent-racing);
      color: #fca5a5;
    }
    .nav-tab.active {
      background: rgba(239, 68, 68, 0.25);
      border-color: var(--accent-racing);
      color: #fef2f2;
      box-shadow: 0 0 12px rgba(239, 68, 68, 0.3);
    }
    .badge-pill {
      display: inline-block;
      padding: 0.2rem 0.65rem;
      border-radius: 999px;
      font-size: 0.75rem;
      font-weight: 700;
      letter-spacing: 0.04em;
      text-transform: uppercase;
      background: rgba(239, 68, 68, 0.2);
      color: #f87171;
      border: 1px solid rgba(248, 113, 113, 0.35);
    }
    .badge-gold { background: rgba(245, 158, 11, 0.2); color: #fbbf24; border-color: rgba(251, 191, 36, 0.35); }
    .badge-cyan { background: rgba(6, 182, 212, 0.2); color: #38bdf8; border-color: rgba(56, 189, 248, 0.35); }
    .badge-purple { background: rgba(168, 85, 247, 0.2); color: #c084fc; border-color: rgba(192, 132, 252, 0.35); }
    .badge-green { background: rgba(34, 197, 94, 0.2); color: #4ade80; border-color: rgba(74, 222, 128, 0.35); }

    .stat-ribbon {
      display: grid;
      grid-template-columns: repeat(auto-fit, minmax(160px, 1fr));
      gap: 0.9rem;
      margin: 1.5rem 0;
    }
    .stat-box {
      background: var(--bg-card);
      border: 1px solid var(--border-subtle);
      border-radius: 10px;
      padding: 1rem;
      text-align: center;
    }
    .stat-box strong {
      display: block;
      font-size: 1.65rem;
      color: var(--accent-gold);
    }
    .stat-box span {
      font-size: 0.82rem;
      opacity: 0.85;
    }
    .car-card {
      background: var(--bg-card);
      border: 1px solid var(--border-subtle);
      border-radius: 12px;
      padding: 1.5rem;
      margin-bottom: 2rem;
    }
    .car-card h3 {
      margin-top: 0;
      color: var(--accent-gold);
      display: flex;
      align-items: center;
      gap: 0.6rem;
      flex-wrap: wrap;
    }
    .table-container {
      overflow-x: auto;
      margin: 1.25rem 0;
      border-radius: 10px;
      border: 1px solid var(--border-subtle);
    }
    table {
      width: 100%;
      border-collapse: collapse;
      text-align: left;
      font-size: 0.85rem;
    }
    th, td {
      padding: 0.65rem 0.85rem;
      border-bottom: 1px solid var(--border-subtle);
    }
    th {
      background: rgba(0, 0, 0, 0.35);
      color: #f8fafc;
    }
    .bar-wrap {
      background: rgba(255, 255, 255, 0.08);
      border-radius: 4px;
      height: 10px;
      width: 100%;
      overflow: hidden;
      margin-top: 4px;
    }
    .bar-fill {
      height: 100%;
      border-radius: 4px;
      background: linear-gradient(90deg, var(--accent-gold), var(--accent-racing));
    }
    details summary {
      cursor: pointer;
      font-weight: 600;
      padding: 0.6rem 0.8rem;
      background: rgba(255, 255, 255, 0.03);
      border-radius: 6px;
      border: 1px solid var(--border-subtle);
      margin: 0.8rem 0;
      user-select: none;
      transition: background 0.2s;
    }
    details summary:hover {
      background: rgba(255, 255, 255, 0.07);
    }
    .color-swatch {
      display: inline-block;
      width: 14px;
      height: 14px;
      border-radius: 3px;
      margin-right: 6px;
      vertical-align: middle;
      border: 1px solid rgba(255, 255, 255, 0.3);
    }
  </style>
</head>
<body>
  <header>
    <div style="display: flex; align-items: center; justify-content: space-between; flex-wrap: wrap; gap: 0.8rem; margin-bottom: 0.6rem;">
      <span class="badge-pill">Apex Drift GP · Katalog Kendaraan</span>
      <span style="font-size: 0.85rem; color: #94a3b8;">10 Mobil Open-Top Tanpa Atap · 100% Prosedural</span>
    </div>
    <h1>Katalog 10 Mobil Tanpa Atap (Open-Top Fleet)</h1>
    <p style="font-size: 1.1rem; color: #cbd5e1; max-width: 900px; margin-top: 0.3rem;">
      Spesifikasi lengkap 10 kendaraan balap <em>open-top</em> (Convertible, Roadster, Buggy, Barchetta, dan Open-Wheel Formula). Seluruh kendaraan menampilkan kokpit terbuka luas di mana avatar Roblox pemain terlihat mengemudi, memegang setir, dan miring saat drifting, didukung model lembar kerja 3D SVG serta rincian part fisik Roblox.
    </p>
  </header>

  <nav class="nav-tabs">
    <a href="index.html" class="nav-tab">📘 GDD &amp; Mekanik</a>
    <a href="cars.html" class="nav-tab active">🏎️ Katalog 10 Mobil</a>
    <a href="tracks.html" class="nav-tab">🏁 Blueprint Track</a>
    <a href="codebase.html" class="nav-tab">💻 Arsitektur Luau</a>
  </nav>

  <div class="stat-ribbon">
    <div class="stat-box">
      <strong>10 Mobil</strong>
      <span>Varian Open-Top Berbeda</span>
    </div>
    <div class="stat-box">
      <strong>219 Part</strong>
      <span>Total Komponen 3D Roblox</span>
    </div>
    <div class="stat-box">
      <strong>5 Tier</strong>
      <span>Tingkatan Kelas Balap</span>
    </div>
    <div class="stat-box">
      <strong>170 st/s</strong>
      <span>Kecepatan Puncak Tertinggi</span>
    </div>
    <div class="stat-box">
      <strong>10 Perk</strong>
      <span>Pasif Sasis Unik Berbeda</span>
    </div>
  </div>

  <section>
    <h2>Perbandingan Skala Armada (Fleet Scale Lineups)</h2>
    <p>Lembar komparasi ukuran dan dimensi seluruh 10 kendaraan dalam skala seragam stud Roblox:</p>

    <div style="margin: 1.5rem 0;">
      <h3 style="color: var(--accent-cyan);">Lineup 1: Mobil 1–5 (Tier 1 – Tier 3)</h3>
      <p style="font-size: 0.9rem; color: #94a3b8;">Solaris Roadster MK-I, Baja Dune Buggy X, Kyoto Touge S2000, Valkyrie Classic '67, Glacier Spike Barchetta</p>
      <img src="assets/lineup-cars-1-5.svg" alt="Lineup Skala Mobil 1-5" loading="lazy" style="width: 100%; border-radius: 8px; border: 1px solid var(--border-subtle); margin-bottom: 1.5rem;"/>
    </div>

    <div style="margin: 1.5rem 0;">
      <h3 style="color: var(--accent-purple);">Lineup 2: Mobil 6–10 (Tier 3 – Tier 5)</h3>
      <p style="font-size: 0.9rem; color: #94a3b8;">Vulcan Forge Track-Day, Cyberpunk Neon Spider, Jungle Viper Ralley-Raid, Aero Formula Zero, Hyperion Astral Speedster</p>
      <img src="assets/lineup-cars-6-10.svg" alt="Lineup Skala Mobil 6-10" loading="lazy" style="width: 100%; border-radius: 8px; border: 1px solid var(--border-subtle); margin-bottom: 1.5rem;"/>
    </div>
  </section>

  <section>
    <h2>Katalog Rinci 10 Mobil Open-Top</h2>
`;

data.cars.forEach((car, index) => {
  const num = index + 1;
  const svg = svgMap[car.id];
  const desc = carDescriptions[car.id] || car.class;
  const tierBadges = {
    1: 'badge-pill badge-green',
    2: 'badge-pill badge-cyan',
    3: 'badge-pill badge-gold',
    4: 'badge-pill badge-purple',
    5: 'badge-pill badge-racing'
  };
  const badgeClass = tierBadges[car.tier] || 'badge-pill';

  html += `
    <article class="car-card" id="${car.id}">
      <h3>
        <span>#${num}. ${car.name}</span>
        <span class="${badgeClass}">Tier ${car.tier} · ${car.class}</span>
      </h3>
      <p style="color: #cbd5e1; font-size: 0.95rem; line-height: 1.5;">${desc}</p>

      <div style="margin: 1rem 0;">
        <img src="assets/${svg}" alt="${car.name} 3D Oblique Model Sheet" loading="lazy" style="width: 100%; border-radius: 8px; border: 1px solid var(--border-subtle);"/>
      </div>

      <div style="display: grid; grid-template-columns: repeat(auto-fit, minmax(280px, 1fr)); gap: 1rem; margin: 1rem 0;">
        <div style="background: rgba(0,0,0,0.25); padding: 1rem; border-radius: 8px; border: 1px solid var(--border-subtle);">
          <h4 style="margin-top: 0; color: var(--accent-cyan);">Statistik Kuantitatif Performa</h4>
          <div style="margin-bottom: 0.6rem;">
            <div style="display: flex; justify-content: space-between; font-size: 0.85rem;">
              <span>Top Speed:</span>
              <strong>${car.stats.topSpeed} studs/s (${car.stats.topSpeedKmh} km/h)</strong>
            </div>
            <div class="bar-wrap"><div class="bar-fill" style="width: ${car.stats.barPercent.topSpeed}%;"></div></div>
          </div>
          <div style="margin-bottom: 0.6rem;">
            <div style="display: flex; justify-content: space-between; font-size: 0.85rem;">
              <span>Akselerasi (0–100 km/h):</span>
              <strong>${car.stats.accel}s (${car.stats.accelRate} st/s&sup2;)</strong>
            </div>
            <div class="bar-wrap"><div class="bar-fill" style="width: ${car.stats.barPercent.accel}%;"></div></div>
          </div>
          <div style="margin-bottom: 0.6rem;">
            <div style="display: flex; justify-content: space-between; font-size: 0.85rem;">
              <span>Handling &amp; Grip:</span>
              <strong>${car.stats.handling}&deg;/s (Grip Factor: ${car.stats.grip})</strong>
            </div>
            <div class="bar-wrap"><div class="bar-fill" style="width: ${car.stats.barPercent.handling}%;"></div></div>
          </div>
          <div style="margin-bottom: 0.6rem;">
            <div style="display: flex; justify-content: space-between; font-size: 0.85rem;">
              <span>Drift Charge Multiplier:</span>
              <strong>${car.stats.driftCharge}&times; (Sudut Slip: ${car.stats.slipAngleMin}&deg;–${car.stats.slipAngleMax}&deg;)</strong>
            </div>
            <div class="bar-wrap"><div class="bar-fill" style="width: ${car.stats.barPercent.driftCharge}%;"></div></div>
          </div>
          <div style="margin-bottom: 0.6rem;">
            <div style="display: flex; justify-content: space-between; font-size: 0.85rem;">
              <span>Kapasitas Nitro:</span>
              <strong>${car.stats.nitroTank}u (+${car.stats.nitroBoost} st/s / ${car.stats.nitroDuration}s)</strong>
            </div>
            <div class="bar-wrap"><div class="bar-fill" style="width: ${car.stats.barPercent.nitroTank}%;"></div></div>
          </div>
          <div>
            <div style="display: flex; justify-content: space-between; font-size: 0.85rem;">
              <span>Massa Sasis &amp; Air Control:</span>
              <strong>${car.stats.mass} kg (Air Control: ${car.stats.airControl}&times;)</strong>
            </div>
            <div class="bar-wrap"><div class="bar-fill" style="width: ${car.stats.barPercent.mass}%;"></div></div>
          </div>
        </div>

        <div style="background: rgba(0,0,0,0.25); padding: 1rem; border-radius: 8px; border: 1px solid var(--border-subtle); display: flex; flex-direction: column; justify-content: space-between;">
          <div>
            <h4 style="margin-top: 0; color: var(--accent-gold);">Pasif Sasis Unik &amp; Syarat Buka</h4>
            <div style="background: rgba(245, 158, 11, 0.1); border: 1px solid rgba(245, 158, 11, 0.3); border-radius: 6px; padding: 0.8rem; margin-bottom: 1rem;">
              <strong style="color: #fbbf24; font-size: 0.95rem;">Perk Sasis:</strong>
              <p style="margin: 0.3rem 0 0 0; font-size: 0.88rem; color: #fef3c7;">${car.stats.passivePerk}</p>
            </div>
            <div style="font-size: 0.85rem; line-height: 1.6;">
              <div><strong>Dimensi Sasis:</strong> Panjang ${car.dimensions.length} st &times; Lebar ${car.dimensions.width} st &times; Tinggi ${car.dimensions.height} st</div>
              <div><strong>Wheelbase / Track:</strong> ${car.dimensions.wheelbase} st / ${car.dimensions.track} st</div>
              <div><strong>Jumlah Komponen 3D:</strong> ${car.parts.length} part terpisah (Motor6D Rigged)</div>
            </div>
          </div>
          <div style="margin-top: 1rem; padding-top: 0.8rem; border-top: 1px solid var(--border-subtle); font-size: 0.9rem;">
            <span style="color: #94a3b8;">Buka Kunci:</span> <strong style="color: #4ade80;">${car.unlock.text}</strong>
          </div>
        </div>
      </div>

      <details>
        <summary>🛠️ Spesifikasi 3D Roblox Parts (${car.parts.length} Komponen Fisik di ServerStorage.CarTemplates)</summary>
        <div class="table-container">
          <table>
            <thead>
              <tr>
                <th>Part Name</th>
                <th>Group</th>
                <th>Size (W &times; H &times; L)</th>
                <th>Local Pos (X, Y, Z)</th>
                <th>Rotasi (&deg;)</th>
                <th>Material</th>
                <th>Warna (RGB)</th>
              </tr>
            </thead>
            <tbody>
`;

  car.parts.forEach(part => {
    const rgbStr = `rgb(${part.color[0]}, ${part.color[1]}, ${part.color[2]})`;
    html += `
              <tr>
                <td><code>${part.name}</code></td>
                <td><span class="badge-pill" style="font-size: 0.7rem; padding: 0.1rem 0.4rem;">${part.group}</span></td>
                <td>${part.size[0].toFixed(1)} &times; ${part.size[1].toFixed(1)} &times; ${part.size[2].toFixed(1)}</td>
                <td>(${part.pos[0].toFixed(2)}, ${part.pos[1].toFixed(2)}, ${part.pos[2].toFixed(2)})</td>
                <td>(${part.rot[0]}&deg;, ${part.rot[1]}&deg;, ${part.rot[2]}&deg;)</td>
                <td>${part.mat}</td>
                <td><span class="color-swatch" style="background: ${rgbStr};"></span>[${part.color.join(', ')}]</td>
              </tr>
`;
  });

  html += `
            </tbody>
          </table>
        </div>
      </details>
    </article>
`;
});

html += `
  </section>

  <footer>
    <p style="text-align: center; font-size: 0.85rem; color: #64748b; margin-top: 2rem;">
      Apex Drift GP: Open-Top Rush &copy; 2026 · Roblox Game Design Document · Dokumen Sah Milestone 2
    </p>
  </footer>
</body>
</html>
`;

const outputPath = path.resolve('workspace/2026-10-24_apex-drift-gp/cars.html');
fs.writeFileSync(outputPath, html, 'utf8');
console.log('cars.html generated successfully at ' + outputPath);
