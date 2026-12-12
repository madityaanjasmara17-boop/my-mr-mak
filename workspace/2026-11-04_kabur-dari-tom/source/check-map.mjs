// Checks the house data and measures it: overlaps, doors on shared walls, reachability
// for Tom and Jerry, walking distance to the nearest refuge from every floor cell, and the
// lengths of the routes the GDD's numbers depend on. Run: node check-map.mjs
import { LEVELS, ROOMS, VOIDS, DOORS, STAIRS, TUNNELS, HIDES, ITEM_SPOTS, NOTE_SPOTS, TOM_POINTS, TRAP_SPOTS, SET_PIECES, VASES, CREAK } from './map-data.mjs';

const room = id => ROOMS.find(r => r.id === id);
const inRect = (x, z, [x0, z0, x1, z1]) => x >= x0 && x <= x1 && z >= z0 && z <= z1;
const isVoid = (level, x, z) => VOIDS.some(v => v.level === level && inRect(x, z, v.rect));

export function checkMap() {
  const errors = [];

  // 1. Rooms on one level never overlap.
  for (const a of ROOMS) for (const b of ROOMS) {
    if (a.id >= b.id || a.level !== b.level) continue;
    const [ax0, az0, ax1, az1] = a.rect, [bx0, bz0, bx1, bz1] = b.rect;
    if (ax0 < bx1 && bx0 < ax1 && az0 < bz1 && bz0 < az1) errors.push(`rooms overlap: ${a.id} / ${b.id}`);
  }

  // 2. Doors lie on a wall that both rooms share, over their whole width.
  for (const d of DOORS) {
    const a = room(d.a), b = room(d.b);
    if (!a || !b) { errors.push(`door ${d.id}: unknown room`); continue; }
    if (a.level !== b.level) errors.push(`door ${d.id}: rooms on different levels`);
    const lo = d.center - d.width / 2, hi = d.center + d.width / 2;
    const span = r => d.axis === 'x' ? [r.rect[1], r.rect[3]] : [r.rect[0], r.rect[2]];
    const faces = r => d.axis === 'x' ? [r.rect[0], r.rect[2]] : [r.rect[1], r.rect[3]];
    if (!faces(a).includes(d.at) || !faces(b).includes(d.at)) errors.push(`door ${d.id}: wall ${d.at} is not shared`);
    for (const r of [a, b]) { const [s0, s1] = span(r); if (lo < s0 || hi > s1) errors.push(`door ${d.id}: runs past the wall of ${r.id}`); }
    for (const v of VOIDS) if (v.level === a.level) {
      const blocked = d.axis === 'x' ? (d.at >= v.rect[0] && d.at <= v.rect[2] && lo < v.rect[3] && hi > v.rect[1]) : (d.at >= v.rect[1] && d.at <= v.rect[3] && lo < v.rect[2] && hi > v.rect[0]);
      if (blocked) errors.push(`door ${d.id}: blocked by ${v.name}`);
    }
    if (!d.jerryOnly && d.width < 10) errors.push(`door ${d.id}: too narrow for Tom`);
  }

  // 3. Every placed point stands in its room, on floor.
  const points = [
    ...HIDES.map(p => ['hide', p]), ...ITEM_SPOTS.map(p => ['item', p]), ...NOTE_SPOTS.map(p => ['note', p]),
    ...TOM_POINTS.map(p => ['tom', p]), ...TRAP_SPOTS.map(p => ['trap', p]), ...SET_PIECES.map(p => ['set', p]), ...VASES.map(p => ['vase', p]),
  ];
  for (const [kind, p] of points) {
    const r = room(p.room);
    if (!r) { errors.push(`${kind} ${p.id}: unknown room ${p.room}`); continue; }
    if (!inRect(p.x, p.z, r.rect)) errors.push(`${kind} ${p.id}: outside ${p.room}`);
    if (isVoid(r.level, p.x, p.z)) errors.push(`${kind} ${p.id}: on the stairs`);
  }
  for (const c of CREAK) { const r = room(c.room); if (!inRect(c.rect[0], c.rect[1], r.rect) || !inRect(c.rect[2], c.rect[3], r.rect)) errors.push(`creak patch outside ${c.room}`); if (isVoid(r.level, c.rect[0], c.rect[1]) || isVoid(r.level, c.rect[2], c.rect[3])) errors.push(`creak patch on stairs in ${c.room}`); }
  for (const link of [...STAIRS, ...TUNNELS]) for (const [rid, x, z] of [link.a, link.b]) {
    const r = room(rid);
    if (!r) { errors.push(`link ${link.id}: unknown room ${rid}`); continue; }
    if (!inRect(x, z, r.rect)) errors.push(`link ${link.id}: end outside ${rid}`);
    if (isVoid(r.level, x, z)) errors.push(`link ${link.id}: end on the stairs in ${rid}`);
  }

  // 4. The walking graph, on a 2-stud grid (cells sit on odd coordinates, walls on even ones).
  const nodes = new Map();
  const key = (level, x, z) => `${level}|${x}|${z}`;
  for (const r of ROOMS) {
    const [x0, z0, x1, z1] = r.rect;
    for (let x = x0 + 1; x < x1; x += 2) for (let z = z0 + 1; z < z1; z += 2) {
      if (isVoid(r.level, x, z)) continue;
      nodes.set(key(r.level, x, z), { level: r.level, room: r.id, x, z, edges: [] });
    }
  }
  const link = (a, b, cost, who) => { a.edges.push({ to: b, cost, who }); b.edges.push({ to: a, cost, who }); };
  const nearest = (rid, x, z) => {
    const r = room(rid); let best = null, bestD = Infinity;
    for (const n of nodes.values()) { if (n.room !== rid) continue; const d = Math.hypot(n.x - x, n.z - z); if (d < bestD) { best = n; bestD = d; } }
    if (!best) throw new Error(`no cell in ${r.id}`);
    return best;
  };
  for (const n of nodes.values()) {
    for (const [dx, dz] of [[2, 0], [0, 2], [2, 2], [2, -2]]) {
      const m = nodes.get(key(n.level, n.x + dx, n.z + dz));
      if (m && m.room === n.room) {
        if (dx && dz && (!nodes.get(key(n.level, n.x + dx, n.z)) || !nodes.get(key(n.level, n.x, n.z + dz)))) continue;
        link(n, m, Math.hypot(dx, dz), 'both');
      }
    }
  }
  for (const d of DOORS) {
    const lv = room(d.a).level, lo = d.center - d.width / 2, hi = d.center + d.width / 2;
    let linked = 0;
    for (let s = Math.ceil(lo) | 1; s < hi; s += 2) {
      const [p, q] = d.axis === 'x' ? [key(lv, d.at - 1, s), key(lv, d.at + 1, s)] : [key(lv, s, d.at - 1), key(lv, s, d.at + 1)];
      const a = nodes.get(p), b = nodes.get(q);
      if (a && b) { link(a, b, 2, d.jerryOnly ? 'jerry' : 'both'); linked++; }
    }
    if (!linked) errors.push(`door ${d.id}: no walkable cells on both sides`);
  }
  for (const s of STAIRS) link(nearest(s.a[0], s.a[1], s.a[2]), nearest(s.b[0], s.b[1], s.b[2]), s.length, 'both');
  for (const t of TUNNELS) link(nearest(t.a[0], t.a[1], t.a[2]), nearest(t.b[0], t.b[1], t.b[2]), t.length, 'jerry');

  // Shortest walking distance from the sources. who = 'jerry' may use tunnels, 'tom' may not.
  const dijkstra = (sources, who) => {
    const dist = new Map(), heap = [];
    const push = (n, d) => {
      if (d >= (dist.get(n) ?? Infinity)) return;
      dist.set(n, d);
      heap.push([d, n]);
      for (let i = heap.length - 1; i > 0;) { const p = (i - 1) >> 1; if (heap[p][0] <= heap[i][0]) break; [heap[p], heap[i]] = [heap[i], heap[p]]; i = p; }
    };
    const pop = () => {
      const top = heap[0], last = heap.pop();
      if (heap.length) {
        heap[0] = last;
        for (let i = 0;;) { const l = 2 * i + 1, r = l + 1; let m = i; if (l < heap.length && heap[l][0] < heap[m][0]) m = l; if (r < heap.length && heap[r][0] < heap[m][0]) m = r; if (m === i) break; [heap[m], heap[i]] = [heap[i], heap[m]]; i = m; }
      }
      return top;
    };
    sources.forEach(n => push(n, 0));
    while (heap.length) {
      const [d, n] = pop();
      if (d > dist.get(n)) continue;
      for (const e of n.edges) if (who === 'jerry' || e.who === 'both') push(e.to, d + e.cost);
    }
    return dist;
  };

  // 5. Reachability.
  const spawn = nearest('nest', -12, 140);
  const jerry = dijkstra([spawn], 'jerry');
  for (const r of ROOMS) if (![...jerry.keys()].some(n => n.room === r.id)) errors.push(`Jerry cannot reach ${r.id}`);
  const tomStart = nearest('library', 190, 124);
  const tom = dijkstra([tomStart], 'tom');
  for (const r of ROOMS) {
    const reached = [...tom.keys()].some(n => n.room === r.id);
    if (r.id === 'nest' && reached) errors.push('Tom can reach the Nest');
    if (r.id !== 'nest' && !reached) errors.push(`Tom cannot reach ${r.id}`);
  }

  // 6. Distance from every floor cell to the nearest refuge, walking.
  const refuges = [...HIDES.map(h => nearest(h.room, h.x, h.z)), ...TUNNELS.flatMap(t => [nearest(t.a[0], t.a[1], t.a[2]), nearest(t.b[0], t.b[1], t.b[2])])];
  const toRefuge = dijkstra(refuges, 'jerry');
  const perRoom = {};
  for (const [n, d] of toRefuge) { const entry = perRoom[n.room] ||= { room: n.room, max: 0, at: null }; if (d > entry.max) { entry.max = d; entry.at = [n.x, n.z]; } }
  const worst = Object.values(perRoom).sort((a, b) => b.max - a.max);

  // 7. Routes.
  const route =(name, a, b) => { const dist = dijkstra([nearest(...a)], 'jerry'); return { name, length: Math.round(dist.get(nearest(...b))) }; };
  const routes = [
    route('Nest to Study door', ['nest', -12, 140], ['hall', 141, 160]),
    route('Safe to Nest (cheese haul)', ['study', 206, 164], ['nest', -18, 150]),
    route('Nest to fuse box', ['nest', -12, 140], ['boiler', 236, 126]),
    route('Nest to Tom\'s bedroom', ['nest', -12, 140], ['tomroom', 50, 140]),
    route('Nest to attic spider corner', ['nest', -12, 140], ['attic', 52, 66]),
    route('Nest to cat flap (Last Run)', ['nest', -12, 140], ['kitchen', 192, 26]),
  ];
  const tomFar = dijkstra([nearest('living', 2, 140)], 'tom');
  const tomStartToNestDoor = Math.round(tomFar.get(tomStart));

  return {
    errors,
    counts: { rooms: ROOMS.length, levels: LEVELS.length, doors: DOORS.length, tunnels: TUNNELS.length, hides: HIDES.length, itemSpots: ITEM_SPOTS.length, noteSpots: NOTE_SPOTS.length, tomPoints: TOM_POINTS.length, trapSpots: TRAP_SPOTS.length, cells: nodes.size },
    refuge: { worst, overall: worst[0] },
    routes,
    tomStartToNestDoor,
  };
}

// Chase maths: how long a sprint from a 20-stud lead lasts, and how far it carries Jerry.
export function chaseTable(modes, { sprint = 16, walk = 10, lead = 20 } = {}) {
  return modes.map(m => {
    const during = sprint - m.chase; // gap change per second while sprinting
    let gap = lead, t = 0, dist = 0;
    const tEmpty = during < 0 ? gap / -during : Infinity;
    if (tEmpty <= m.stamina) { t = tEmpty; dist = sprint * t; gap = 0; }
    else { t = m.stamina; dist = sprint * t; gap += during * m.stamina; const close = m.chase - walk; const more = gap / close; t += more; dist += walk * more; }
    return { mode: m.name, chase: m.chase, stamina: m.stamina, seconds: +t.toFixed(1), studs: Math.round(dist) };
  });
}

if (process.argv[1]?.endsWith('check-map.mjs')) {
  const result = checkMap();
  console.log(JSON.stringify({ errors: result.errors, counts: result.counts, overallWorst: result.refuge.overall, worst: result.refuge.worst.slice(0, 8), routes: result.routes, tomStartToNestDoor: result.tomStartToNestDoor }, null, 1));
  process.exit(result.errors.length ? 1 : 0);
}
