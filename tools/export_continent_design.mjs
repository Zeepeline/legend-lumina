#!/usr/bin/env node
// Sumber geometri adalah desain yang disetujui, bukan bentuk pesisir perkiraan.
import fs from 'node:fs';
import vm from 'node:vm';
import crypto from 'node:crypto';
import { fileURLToPath } from 'node:url';
import path from 'node:path';

const root = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..');
const source = 'docs/previews/benua_lumina_concept.html';
const html = fs.readFileSync(path.join(root, source), 'utf8');
const SCALE = 1.65, WORLD_SCALE = 32;
const T = (x, y) => [250 + (x - 250) * SCALE, 205 + (y - 205) * SCALE];
const world = p => p.map(v => Math.round(v * WORLD_SCALE * 1e6) / 1e6);
const distance = (a, b) => Math.hypot(a[0] - b[0], a[1] - b[1]);
const mix = (a, b, t) => a.map((v, i) => v + (b[i] - v) * t);

// Hanya evaluasi ekspresi array yang dipilih; jangan jalankan skrip/DOM HTML.
function arraySource(name) {
  const marker = new RegExp(`const\\s+${name}\\s*=\\s*\\[`).exec(html);
  if (!marker) throw new Error(`Array sumber tidak ditemukan: ${name}`);
  const start = marker.index + marker[0].lastIndexOf('[');
  let depth = 0, quote = '', escaped = false;
  for (let i = start; i < html.length; i++) {
    const c = html[i];
    if (quote) {
      if (escaped) escaped = false;
      else if (c === '\\') escaped = true;
      else if (c === quote) quote = '';
    } else if ('\'"`'.includes(c)) quote = c;
    else if (c === '[') depth++;
    else if (c === ']' && --depth === 0) return html.slice(start, i + 1);
  }
  throw new Error(`Array sumber tidak ditutup: ${name}`);
}
function array(name, context = {}) {
  return vm.runInNewContext(`(${arraySource(name)})`, context, { timeout: 1000, contextCodeGeneration: { strings: false, wasm: false } });
}
function pathById(id) {
  const match = html.match(new RegExp(`<path\\b[^>]*\\bid="${id}"[^>]*\\bd="([^"]+)"`));
  if (!match) throw new Error(`Path sumber tidak ditemukan: ${id}`);
  return match[1];
}
function projectPath(d) {
  // Menyamai projectPath di preview, termasuk pembulatan dua desimalnya.
  let x = true;
  return d.replace(/-?\d+(?:\.\d+)?/g, value => {
    const n = +value, result = x ? 250 + (n - 250) * SCALE : 205 + (n - 205) * SCALE;
    x = !x;
    return result.toFixed(2);
  });
}

// SVG M/L/H/V/C/Q/Z absolut/relatif, termasuk pengulangan parameter implisit.
// Subdivisi de Casteljau menjaga jarak <=32 px dan kesalahan kurva <0,32 px dunia.
export function samplePath(d, transform = p => p) {
  const tokens = d.match(/[a-zA-Z]|[-+]?(?:\d*\.\d+|\d+\.?\d*)(?:[eE][-+]?\d+)?/g) || [];
  let i = 0, command = '', current = [0, 0], first = [0, 0], quadraticControl = null;
  const result = [];
  const emit = p => { if (!result.length || distance(result.at(-1), p) > 1e-10) result.push(p); };
  const line = (a, b) => {
    const steps = Math.max(1, Math.ceil(distance(a, b)));
    for (let k = 1; k <= steps; k++) emit(mix(a, b, k / steps));
  };
  const bezier = controls => {
    let length = 0;
    for (let k = 1; k < controls.length; k++) length += distance(controls[k - 1], controls[k]);
    const chord = distance(controls[0], controls.at(-1));
    if (length <= 1 && length - chord <= 0.0002) { emit(controls.at(-1)); return; }
    const levels = [controls];
    while (levels.at(-1).length > 1) levels.push(levels.at(-1).slice(1).map((p, k) => mix(levels.at(-1)[k], p, .5)));
    bezier(levels.map(level => level[0]));
    bezier(levels.map(level => level.at(-1)).reverse());
  };
  const number = () => {
    if (i >= tokens.length || /^[a-z]$/i.test(tokens[i])) throw new Error(`Parameter path tidak lengkap: ${d}`);
    return Number(tokens[i++]);
  };
  while (i < tokens.length) {
    if (/^[a-z]$/i.test(tokens[i])) command = tokens[i++];
    const upper = command.toUpperCase(), relative = command !== upper;
    const origin = current;
    const point = () => { const p = [number(), number()]; return relative ? [p[0] + origin[0], p[1] + origin[1]] : p; };
    if (upper === 'Z') { line(transform(current), transform(first)); current = first; command = ''; continue; }
    if (upper === 'M') { current = point(); first = current; emit(transform(current)); command = relative ? 'l' : 'L'; }
    else if (upper === 'L' || upper === 'H' || upper === 'V') {
      const target = upper === 'L' ? point() : upper === 'H' ? [number() + (relative ? current[0] : 0), current[1]] : [current[0], number() + (relative ? current[1] : 0)];
      line(transform(current), transform(target)); current = target;
    } else if (upper === 'C' || upper === 'Q') {
      const controls = [current, point()];
      if (upper === 'C') controls.push(point());
      controls.push(point()); bezier(controls.map(transform)); current = controls.at(-1);
      quadraticControl = upper === 'Q' ? controls[1] : null;
    } else if (upper === 'T') {
      const control = quadraticControl ? current.map((n, k) => 2 * n - quadraticControl[k]) : current;
      const target = point(); bezier([current, control, target].map(transform)); current = target; quadraticControl = control;
    } else throw new Error(`Perintah SVG belum didukung: ${command}`);
    if (!['Q', 'T'].includes(upper)) quadraticControl = null;
  }
  return result;
}
function pointAt(points, fraction) {
  const lengths = points.slice(1).map((p, i) => distance(points[i], p));
  let remaining = lengths.reduce((a, b) => a + b, 0) * fraction;
  for (let i = 0; i < lengths.length; i++) {
    if (remaining <= lengths[i]) return mix(points[i], points[i + 1], lengths[i] ? remaining / lengths[i] : 0);
    remaining -= lengths[i];
  }
  return points.at(-1);
}

const paths = new Map(), roads = [];
function road(id, d, kind = 'major', extra = {}) {
  const points = samplePath(d);
  paths.set(id, points);
  roads.push({ id, kind, width: kind === 'major' ? 32 : 18, points: points.map(world), source_path: d, ...extra });
}
for (const [id, d, fixed] of array('routeData')) road(id, fixed ? d : projectPath(d), id === 'forest-trail' ? 'trail' : 'major');
road('gate-road', `M219.7 294.4C205 355 275 380 252 447Q237 485 ${T(250, 417.5)}`);
for (const [id, base] of array('plannedData')) {
  let d = projectPath(base);
  if (id === 'capital') d = d.replace(/^M[^C]+C[^C]+C/, `M377.8 206.7C460 189 520 246 ${T(541, 233)}C`);
  if (id === 'new-central') d = `M${T(337, 354)}C365 440 315 452 252 447`;
  road(id, d, 'major', { planned: true });
}
const nodePoints = new Map();
const regionMarkers = array('data').map(([id, name, x, y]) => {
  const position = id.startsWith('k') ? [x, y] : T(x, y);
  nodePoints.set(id, position);
  return { id, name, position: world(position), kind: id.startsWith('k') ? 'city' : id === 'village' ? 'village' : 'wilderness', status: 'present' };
});
for (const [name, x, y, radius] of array('future')) {
  const index = regionMarkers.filter(m => m.kind === 'reserved_village').length;
  const id = name === 'Ibu kota kerajaan' ? 'capital' : ['new-west', 'new-central', 'new-east', 'new-south'][index];
  nodePoints.set(id, T(x, y));
  regionMarkers.push({ id, name, position: world(T(x, y)), kind: id === 'capital' ? 'reserved_city' : 'reserved_village', status: 'reserved', radius: radius * WORLD_SCALE });
}
for (const [id, name, x, y] of [['cave', 'Gua Batu', 489, 486], ['training', 'Arena Latihan', 315.5, 536.5]]) {
  regionMarkers.push({ id, name, position: world(T(x, y)), kind: 'wilderness', status: 'present' });
}
const landmarks = array('landmarkData').map(([id, name, x, y, route, fraction, description]) => {
  const p = T(x, y), a = pointAt(paths.get(route), fraction);
  nodePoints.set(id, p);
  road(`spur-${id}`, `M${p}C${p[0] - 12} ${p[1] - 28} ${a[0] + 24} ${a[1] + 22} ${a}`, 'trail', { connects_to: route, fraction });
  return { id, name, position: world(p), radius: (id === 'ruins' ? 67 : 26) * WORLD_SCALE, route, fraction, access: world(a), description, status: 'reserved' };
});
const valleyJoin = 'valley-junction';
nodePoints.set(valleyJoin, pointAt(paths.get('village-meadow'), .90));
const junctions = [
  { id: 'central-junction', position: world([252, 447]), routes: ['gate-road', 'new-central'] },
  { id: valleyJoin, position: world(nodePoints.get(valleyJoin)), routes: ['village-meadow', 'S1'] },
  ...landmarks.map(l => ({ id: `access-${l.id}`, position: l.access, routes: [l.route, `spur-${l.id}`] })),
];
const shortcuts = array('shortcutData', { nodePoints, valleyJoin }).map(s => {
  road(s.id, s.d, 'trail', { shortcut: true, from: s.from, to: s.to });
  return { id: s.id, name: s.name, from: s.from, to: s.to, factor: s.factor, description: s.description, risk: s.risk, unlock: s.unlock, status: 'reserved', points: paths.get(s.id).map(world), width: 18 };
});
const rivers = ['upstream', 'outlet', 'middle', 'estuary', 'tributary-north', 'tributary-south'].map((id, i) => ({
  id, points: samplePath(pathById(id), p => T(...p)).map(world), width: [3.5, 6, 8, 11, 3.5, 3][i] * SCALE * WORLD_SCALE,
}));
const hydrology = html.match(/<g id="hydrology"[\s\S]*?<g id="flow-arrows"/)[0];
const lakePath = hydrology.match(/<path d="([^"]+)" fill="#41888b"/)[1];
const estuaryPath = hydrology.match(/<path d="([^"]+)" fill="#4e949a" stroke="none"/)[1];
const activities = array('activities').map(d => {
  let p;
  if (d.base) p = T(...d.base);
  else if (d.water) p = pointAt(samplePath(pathById(d.water), q => T(...q)), d.f);
  else { p = pointAt(paths.get(d.route), d.f); p = [p[0] + (d.offset?.[0] || 0), p[1] + (d.offset?.[1] || 0)]; }
  const a = pointAt(paths.get(d.route), d.accessF ?? d.f);
  road(`activity-${d.n}`, `M${p}Q${p[0] - 18} ${a[1] + 12} ${a}`, 'trail', { connects_to: d.route, fraction: d.accessF ?? d.f });
  return { id: `activity-${d.n}`, number: d.n, name: d.name, type: d.type, icon: d.icon, position: world(p), access: world(a), route: d.route, description: d.description, status: 'reserved' };
});
const biomes = [...html.matchAll(/<ellipse cx="([\d.-]+)" cy="([\d.-]+)" rx="([\d.-]+)" ry="([\d.-]+)" fill="url\(#(grassland|flower_meadow|autumn_woods|pine_highlands|golden_steppe|river_valley|woodland|wetland)\)"(?: opacity="([\d.]+)")?\/>/g)].map((m, index) => ({
  id: `biome-${index}`, kind: m[5], center: world(T(+m[1], +m[2])), radii: [+m[3] * SCALE * WORLD_SCALE, +m[4] * SCALE * WORLD_SCALE], opacity: +(m[6] || 1),
}));
const coast = samplePath(pathById('coast'), p => T(...p)).map(world);
// Desa Pesisir duduk di pantai: scene 1792 px ini punya garis air di y=1676 pada kedua tepinya,
// jadi pesisir di sekitarnya digeser halus agar bertemu di sana. Siluet benua praktis tidak berubah.
const FISHING_VILLAGE = { id: 'new-south', width: 1792, shoreline: 1676, spawn: [950, 640], blend: 1600 };
function seatFishingVillage() {
  const marker = regionMarkers.find(m => m.id === FISHING_VILLAGE.id);
  const left = Math.round((marker.position[0] - 896) / 16) * 16, right = left + FISHING_VILLAGE.width;
  const inland = marker.position[1] + 1000;
  const shoreAt = x => Math.max(...coast.flatMap((a, i) => {
    const b = coast[(i + 1) % coast.length];
    return (a[0] > x) !== (b[0] > x) && a[1] > inland ? [a[1] + (x - a[0]) * (b[1] - a[1]) / (b[0] - a[0])] : [];
  }));
  const shores = [shoreAt(left), shoreAt(right)];
  const top = Math.round(((shores[0] + shores[1]) / 2 - FISHING_VILLAGE.shoreline) / 16) * 16;
  const shifts = shores.map(y => top + FISHING_VILLAGE.shoreline - y);
  const ease = t => { const u = Math.max(0, 1 - t); return u * u * (3 - 2 * u); };
  for (const p of coast) {
    if (p[1] <= inland) continue;
    if (p[0] < left) p[1] += shifts[0] * ease((left - p[0]) / FISHING_VILLAGE.blend);
    else if (p[0] > right) p[1] += shifts[1] * ease((p[0] - right) / FISHING_VILLAGE.blend);
    else p[1] += shifts[0] + (shifts[1] - shifts[0]) * (p[0] - left) / FISHING_VILLAGE.width;
  }
  const gate = left + FISHING_VILLAGE.spawn[0];
  marker.position = [gate, top + FISHING_VILLAGE.spawn[1]];
  const access = roads.find(r => r.id === 'new-south');
  for (const target of [[gate, top - 120], [gate, top + 200]]) {
    const from = access.points.at(-1), steps = Math.ceil(distance(from, target) / 32);
    for (let k = 1; k <= steps; k++) access.points.push(mix(from, target, k / steps));
  }
  console.log(`Desa Pesisir: kiri ${left}, atas ${top}, geser pantai ${shifts.map(Math.round)}`);
}
seatFishingVillage();
const relief = array('ridges').map((r, i) => ({ id: `relief-${i}`, name: r.name, color: r.fill, opacity: r.opacity, points: samplePath(r.d, p => T(...p)).map(world) }));
const dangerSource = html.slice(html.indexOf('// Peralihan membungkus'));
const dangerZones = [...dangerSource.matchAll(/for\(const\[cx,cy,rx,ry\]of (\[\[.*?\]\])\)el\('ellipse'.*?fill:'(#[a-f0-9]+)'/g)].flatMap((m, group) =>
  vm.runInNewContext(m[1], {}, { timeout: 1000 }).map(([x, y, rx, ry], i) => ({ id: `danger-${group}-${i}`, kind: ['transition', 'wild', 'settled'][group], center: world(T(x, y)), radii: [rx * SCALE * WORLD_SCALE, ry * SCALE * WORLD_SCALE] })));
const data = {
  version: 1, source, source_sha256: crypto.createHash('sha256').update(html).digest('hex'), world_scale: WORLD_SCALE,
  coordinate_space: 'world_pixels', projection: { scale: SCALE, center: [250, 205], city_markers_fixed: true },
  notes: ['Geometri pesisir, danau dan enam sungai berasal langsung dari path SVG desain terakhir.', 'Salju tidak termasuk desain benua.', 'Desa baru, ibu kota, landmark, aktivitas dan pintasan masih cadangan konten; geometri disediakan untuk integrasi.', 'Jalan utama selebar 32 px dunia, setapak 18 px; tebal sungai mengikuti jejak air pratinjau.'],
  coast, lake: samplePath(lakePath, p => T(...p)).map(world), water_polygons: [{ id: 'estuary-mouth', points: samplePath(estuaryPath, p => T(...p)).map(world) }],
  rivers, roads, region_markers: regionMarkers, landmarks, activities, shortcuts, biomes, relief, danger_zones: dangerZones, junctions,
  bridges: [[244, 484], [390, 588.5], [451, 625.5], [791, 601], [380, 382]].map((p, i) => ({ id: `bridge-${i + 1}`, position: world(T(...p)), orientation: 'horizontal', length: 36 * WORLD_SCALE, width: 10 * WORLD_SCALE, shortcut: i === 4 ? 'S1' : '' })),
};
const output = path.join(root, 'godot/data/world/benua_design.json');
fs.mkdirSync(path.dirname(output), { recursive: true });
fs.writeFileSync(output, JSON.stringify(data) + '\n');
console.log(`Geografi diekspor: ${coast.length} titik pesisir, ${rivers.length} sungai, ${roads.length} ruas jalan, ${landmarks.length} landmark, ${activities.length} aktivitas.`);
