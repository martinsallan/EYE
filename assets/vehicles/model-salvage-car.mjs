import { writeFileSync } from 'node:fs';
import { deflateSync } from 'node:zlib';

// The native authoring dimensions follow the chapter chassis. Local -Z is the nose.
const add = (a, b) => a.map((x, i) => x + b[i]);
const sub = (a, b) => a.map((x, i) => x - b[i]);
const mul = (a, scale) => a.map(x => x * scale);
const dot = (a, b) => a.reduce((sum, x, i) => sum + x * b[i], 0);
const cross = ([x, y, z], [a, b, c]) => [y * c - z * b, z * a - x * c, x * b - y * a];
const unit = a => mul(a, 1 / Math.hypot(...a));
const mean = points => mul(points.reduce(add), 1 / points.length);
const radians = degrees => degrees * Math.PI / 180;

const palette = {};
const swatches = [];
function finish(name, hex, metallicFactor, roughnessFactor, emissiveFactor) {
  swatches.push(hex.match(/../g).map(v => parseInt(v, 16)));
  palette[name] = { name, pbrMetallicRoughness: { baseColorTexture: { index: 0 }, metallicFactor, roughnessFactor } };
  if (emissiveFactor) palette[name].emissiveFactor = emissiveFactor;
  return name;
}
const oxide = finish('Vermelho óxido', '944737', 0.11, 0.72);
const redDark = finish('Vermelho óxido nas dobras', '71372b', 0.12, 0.77);
const teal = finish('Verde-petróleo', '49736c', 0.13, 0.73);
const tealDark = finish('Verde-petróleo escuro', '3a5551', 0.14, 0.78);
const frame = finish('Aço grafite', '42474a', 0.55, 0.65);
const iron = finish('Aço gasto', '777a77', 0.57, 0.56);
const repair = finish('Chapa de reposição', '73685d', 0.41, 0.76);
const black = finish('Ferro escurecido', '262b2c', 0.29, 0.81);
const rubber = finish('Borracha', '292a29', 0, 0.88);
const tread = finish('Banda de rodagem', '373833', 0, 0.91);
const leather = finish('Couro marrom', '64473a', 0, 0.83);
const leatherWear = finish('Couro no encosto', '78594a', 0, 0.81);
const brass = finish('Latão', 'be944d', 0.62, 0.55);
const lamp = finish('Lente marfim', 'f0d3a5', 0.05, 0.37, [0.38, 0.24, 0.11]);
const tail = finish('Lente vermelha', 'b02f26', 0.04, 0.42, [0.21, 0.015, 0.01]);
const stencil = finish('Estêncil creme', 'dac49d', 0, 0.81);

const objects = [];
function object(name, pivot = [0, 0, 0]) {
  const entry = { name, pivot, surfaces: new Map() };
  objects.push(entry);
  return entry;
}

function face(mesh, material, corners, inside) {
  let normal = cross(sub(corners[1], corners[0]), sub(corners[2], corners[0]));
  if (Math.hypot(...normal) < 1e-8) throw new Error('Degenerate face on ' + mesh.name);
  if (dot(normal, sub(mean(corners), inside)) < 0) {
    corners = corners.toReversed();
    normal = mul(normal, -1);
  }
  normal = unit(normal);
  if (!mesh.surfaces.has(material)) mesh.surfaces.set(material, []);
  const triangles = mesh.surfaces.get(material);
  for (let i = 1; i < corners.length - 1; i++) {
    triangles.push({ points: [corners[0], corners[i], corners[i + 1]], normal });
  }
}

function loft(mesh, material, sections, endMaterial = material, caps = true) {
  const count = sections[0].length;
  for (let ring = 1; ring < sections.length; ring++) {
    const before = sections[ring - 1];
    const after = sections[ring];
    const inside = mean([...before, ...after]);
    for (let i = 0; i < count; i++) {
      const next = (i + 1) % count;
      face(mesh, material, [before[i], before[next], after[next], after[i]], inside);
    }
  }
  if (caps) {
    face(mesh, endMaterial, sections[0], mean(sections[1]));
    face(mesh, endMaterial, sections.at(-1), mean(sections.at(-2)));
  }
}

function outline(width, depth, cut) {
  cut = Math.min(cut, width * 0.44, depth * 0.44);
  const x = width / 2;
  const z = depth / 2;
  return [[-x + cut, -z], [x - cut, -z], [x, -z + cut], [x, z - cut],
    [x - cut, z], [-x + cut, z], [-x, z - cut], [-x, -z + cut]];
}

function block(mesh, material, position, [width, height, depth], bevel = 0.025, transform = p => p) {
  const rim = height / 2 - bevel;
  const rings = [[-height / 2, bevel], [-rim, 0], [rim, 0], [height / 2, bevel]];
  loft(mesh, material, rings.map(([y, inset]) => outline(width - 2 * inset, depth - 2 * inset, bevel)
    .map(([x, z]) => add(position, transform([x, y, z])))));
}

function plate(mesh, material, profile, thickness) {
  const n = unit(cross(sub(profile[1], profile[0]), sub(profile[2], profile[0])));
  loft(mesh, material, [profile.map(p => add(p, mul(n, -thickness / 2))),
    profile.map(p => add(p, mul(n, thickness / 2)))]);
}

function beam(mesh, material, a, b, width, depth, bevel = 0.023) {
  const y = unit(sub(b, a));
  const reference = Math.abs(y[2]) > 0.85 ? [1, 0, 0] : [0, 0, 1];
  const x = unit(cross(y, reference));
  const z = cross(x, y);
  block(mesh, material, mean([a, b]), [width, Math.hypot(...sub(b, a)), depth], bevel,
    ([u, v, w]) => add(add(mul(x, u), mul(y, v)), mul(z, w)));
}

function circle(center, tangent, radius, sides, axis = [0, 1, 0]) {
  const u = unit(cross(tangent, axis));
  const v = cross(tangent, u);
  return Array.from({ length: sides }, (_, i) => {
    const angle = 2 * Math.PI * i / sides;
    return add(center, add(mul(u, radius * Math.cos(angle)), mul(v, radius * Math.sin(angle))));
  });
}

function pipe(mesh, material, path, radius, sides = 10) {
  const tangents = path.map((_, i) =>
    unit(sub(path[Math.min(i + 1, path.length - 1)], path[Math.max(0, i - 1)])));
  const axes = [[1, 0, 0], [0, 1, 0], [0, 0, 1]];
  const alignment = axis => Math.max(...tangents.map(tangent => Math.abs(dot(tangent, axis))));
  axes.sort((a, b) => alignment(a) - alignment(b));
  loft(mesh, material, path.map((p, i) => circle(p, tangents[i], radius, sides, axes[0])));
}

const chassis = object('Chassi e para-choques');
block(chassis, black, [0, 0, 0], [5.6, 0.43, 8.03], 0.08);
block(chassis, frame, [0, 0.31, -0.13], [5.5, 0.31, 3.25], 0.065);
block(chassis, frame, [0, 0.68, 2.97], [5.95, 0.29, 2.75], 0.065);
block(chassis, iron, [0, 0.11, -4.26], [6.92, 0.56, 0.57], 0.105);
block(chassis, black, [0, 0.18, -4.559], [3.52, 0.15, 0.11]);
block(chassis, frame, [0, 0.44, 4.35], [6.74, 0.51, 0.38], 0.065);
pipe(chassis, iron, [[-0.19, 0.11, -4.56], [-0.23, -0.16, -4.7], [-0.13, -0.31, -4.76],
  [0.13, -0.31, -4.76], [0.23, -0.16, -4.7], [0.19, 0.11, -4.56]], 0.063, 8);

const hood = object('Capô e frente em cunha');
loft(hood, oxide, [
  [[-2.57, 1.28, -4.22], [2.57, 1.28, -4.22], [2.53, 1.48, -4.22], [-2.53, 1.48, -4.22]],
  [[-2.76, 1.72, -2.84], [2.76, 1.72, -2.84], [2.70, 1.96, -2.84], [-2.70, 1.96, -2.84]],
], redDark);
plate(hood, black, [[-1.63, 0.39, -4.20], [1.63, 0.39, -4.20], [2.28, 1.40, -4.08], [-2.28, 1.40, -4.08]], 0.12);
block(hood, frame, [0, 0.41, -4.274], [3.34, 0.11, 0.16]);
for (let i = -5; i <= 5; i++) {
  block(hood, iron, [i * 0.253, 0.9, -4.19], [0.105, 0.91, 0.12], 0.018);
}
block(hood, redDark, [0, 1.80, -1.4], [5.31, 0.31, 0.44], 0.065);
for (const side of [-1, 1]) {
  loft(hood, oxide, [
    [[side * 1.62, 1.73, -2.91], [side * 2.72, 1.68, -2.91],
      [side * 2.72, 1.92, -2.91], [side * 1.62, 1.96, -2.91]],
    [[side * 1.48, 1.65, -1.49], [side * 2.68, 1.57, -1.49],
      [side * 2.68, 1.83, -1.49], [side * 1.48, 1.96, -1.49]],
  ]);
  plate(hood, redDark, [[side * 1.62, 0.38, -4.28], [side * 2.36, 0.38, -4.26],
    [side * 2.71, 1.39, -4.23], [side * 2.29, 1.43, -4.24]], 0.18);
  plate(hood, black, [[side * 1.85, 0.95, -4.381], [side * 2.55, 0.9, -4.381],
    [side * 2.66, 1.27, -4.375], [side * 2.01, 1.34, -4.375]], 0.068);
  plate(hood, lamp, [[side * 1.95, 1.08, -4.419], [side * 2.54, 1.02, -4.419],
    [side * 2.57, 1.18, -4.415], [side * 2.02, 1.23, -4.415]], 0.025);
  pipe(chassis, iron, [[side * 2.84, 0.09, -4.53], [side * 2.84, 0.09, -4.62]], 0.12, 6);
  block(chassis, black, [side * 2.69, 0.48, 4.57], [0.66, 0.26, 0.09]);
  block(chassis, tail, [side * 2.69, 0.48, 4.63], [0.52, 0.15, 0.08], 0.023);
}
for (let i = 0; i < 7; i++) {
  const x = 1.8 + i * 0.135;
  const z = -3.93 + i * 0.113;
  const y = 1.488 + (z + 4.22) * (0.48 / 1.38);
  beam(hood, repair, [x - 0.09, y - 0.009, z - 0.045], [x + 0.09, y + 0.019, z + 0.037], 0.037, 0.037, 0.007);
}

const engine = object('Motor exposto', [0, 1.26, -2.32]);
block(engine, black, [0, 0.99, -2.23], [2.7, 0.90, 1.89], 0.085);
block(engine, iron, [0, 1.61, -2.20], [2.06, 0.39, 1.14], 0.11);
block(engine, frame, [0, 1.85, -2.20], [1.18, 0.14, 0.85], 0.034);
for (let i = -1; i <= 1; i++) {
  const z = -2.21 + 0.32 * i;
  pipe(engine, iron, [[1.02, 1.49, z], [1.36, 1.47, z], [1.42, 1.29, z], [1.65, 1.03, z + 0.13]], 0.086);
  pipe(engine, black, [[-0.71, 1.81, z], [-0.71, 1.90, z]], 0.075, 6);
  pipe(engine, black, [[0.71, 1.81, z], [0.71, 1.90, z]], 0.075, 6);
}

const cage = object('Santo-antônio e estribos');
beam(cage, iron, [-2.57, 3.53, 2.0], [2.57, 3.53, 2.0], 0.3, 0.31);
for (const side of [-1, 1]) {
  const x = side * 2.77;
  beam(cage, iron, [side * 3.0, 0.70, 0.86], [side * 2.57, 3.53, 2.0], 0.32, 0.33);
  plate(cage, frame, [[x, 0.81, 1.07], [x, 0.84, 2.94], [x, 2.67, 1.76]], 0.13);
  beam(cage, frame, [x, 0.88, 2.93], [x, 2.62, 1.78], 0.23, 0.24);
  block(cage, frame, [side * 2.79, 0.31, -0.07], [0.50, 0.54, 3.26], 0.061);
  block(cage, iron, [side * 3.31, 0.15, -0.05], [0.90, 0.21, 2.81], 0.052);
  for (let i = -2; i <= 2; i++) {
    const z = i * 0.49;
    plate(cage, black, [[side * 3.03, 0.26, z - 0.10], [side * 3.51, 0.26, z + 0.04],
      [side * 3.49, 0.26, z + 0.16], [side * 3.01, 0.26, z + 0.02]], 0.035);
  }
  const seat = object(side < 0 ? 'Banco do piloto' : 'Banco do passageiro', [side * 1.65, 0.825, 0]);
  const seatX = side * 1.65;
  block(seat, black, [seatX, 0.63, 0.0], [1.94, 0.22, 1.91], 0.065);
  block(seat, leather, [seatX, 0.94, 0.0], [2.06, 0.42, 1.94], 0.098);
  beam(seat, leather, [seatX, 1.00, 0.92], [seatX, 2.24, 1.18], 1.97, 0.34, 0.11);
  beam(seat, leatherWear, [seatX, 1.22, 0.77], [seatX, 2.09, 0.98], 1.42, 0.24, 0.074);
  block(seat, leather, [seatX, 2.28, 1.12], [1.46, 0.37, 0.38], 0.087);
}

const dash = object('Painel e volante');
block(dash, frame, [0, 1.59, -1.34], [4.95, 0.36, 0.33], 0.07);
block(dash, black, [-1.66, 1.65, -1.144], [1.23, 0.29, 0.10], 0.031);
for (const x of [-1.93, -1.56]) pipe(dash, iron, [[x, 1.70, -1.08], [x, 1.70, -1.03]], 0.106, 10);
pipe(dash, black, [[-1.65, 1.61, -1.26], [-1.65, 1.83, -0.63]], 0.11);
const steeringCenter = [-1.65, 1.85, -0.66];
const wheelCircle = (angle, radius) => add(steeringCenter,
  [Math.cos(angle) * radius, Math.sin(angle) * radius * 0.91, Math.sin(angle) * radius * -0.41]);
pipe(dash, rubber, Array.from({ length: 19 }, (_, i) => wheelCircle(i * Math.PI / 9, 0.46)), 0.059, 8);
for (let i = 0; i < 3; i++) beam(dash, iron, steeringCenter, wheelCircle(i * Math.PI * 2 / 3, 0.44), 0.075, 0.085, 0.012);
block(dash, black, steeringCenter, [0.28, 0.22, 0.14], 0.04);

for (const side of [-1, 1]) {
  for (const axle of [-1, 1]) {
    const wheelName = (axle < 0 ? 'dianteira' : 'traseira') + (side < 0 ? ' esquerda' : ' direita');
    const center = [side * 3.67, 0.69, axle * 2.82];
    const fender = object('Caixa de roda ' + wheelName, center);
    const arch = [[-1.54, 0.92], [-1.28, 1.48], [-0.69, 2.19], [0.67, 2.19], [1.20, 1.57], [1.51, 0.99]];
    for (let i = 1; i < arch.length; i++) {
      const [a, b] = [arch[i - 1], arch[i]];
      const onArch = ([z, y], x, inset = 0) => [side * x, y - inset, center[2] + z];
      plate(fender, i === 3 ? tealDark : teal, [onArch(a, 2.68), onArch(a, 3.91), onArch(b, 3.91), onArch(b, 2.68)], 0.12);
      plate(fender, teal, [onArch(a, 3.91), onArch(a, 4.29, 0.24), onArch(b, 4.29, 0.24), onArch(b, 3.91)], 0.09);
    }
    if (side > 0 && axle < 0) {
      plate(fender, repair, [[4.30, 1.18, -1.48], [4.30, 1.37, -2.12], [4.30, 1.84, -2.19], [4.30, 1.67, -1.85]], 0.07);
      for (const [y, z] of [[1.32, -1.68], [1.65, -2.06]]) pipe(fender, iron, [[4.32, y, z], [4.38, y, z]], 0.073, 6);
    }
    for (const z of [-0.52, 0.52]) pipe(fender, iron, [[side * 3.72, 2.23, center[2] + z], [side * 3.72, 2.30, center[2] + z]], 0.072, 6);

    const wheel = object('Roda ' + wheelName, center);
    const radial = [[-0.51, 0.72], [-0.47, 0.99], [-0.32, 1.16], [-0.19, 1.21],
      [0.19, 1.21], [0.32, 1.16], [0.47, 0.99], [0.49, 0.72], [0.39, 0.61], [-0.40, 0.61]];
    const sections = [...radial, radial[0]].map(([x, radius]) =>
      circle(add(center, [x, 0, 0]), [1, 0, 0], radius, 24));
    // Use a reference inside the rubber cross section, including on the inner wall.
    for (let band = 1; band < sections.length; band++) {
      for (let i = 0; i < 24; i++) {
        const j = (i + 1) % 24;
        const points = [sections[band - 1][i], sections[band - 1][j], sections[band][j], sections[band][i]];
        const radialDirection = unit(sub(mean(points), [mean(points)[0], center[1], center[2]]));
        face(wheel, rubber, points, add(center, mul(radialDirection, 0.87)));
      }
    }
    pipe(wheel, frame, [add(center, [-0.50, 0, 0]), add(center, [0.50, 0, 0])], 0.72, 20);
    pipe(wheel, iron, [add(center, [side * 0.49, 0, 0]), add(center, [side * 0.56, 0, 0])], 0.59, 16);
    pipe(wheel, frame, [add(center, [side * 0.55, 0, 0]), add(center, [side * 0.65, 0, 0])], 0.31, 12);
    for (let i = 0; i < 6; i++) {
      const a = i * Math.PI / 3;
      const lug = add(center, [side * 0.56, 0.43 * Math.cos(a), 0.43 * Math.sin(a)]);
      pipe(wheel, iron, [lug, add(lug, [side * 0.065, 0, 0])], 0.066, 6);
    }
    for (let i = 0; i < 18; i++) {
      for (const row of [-1, 1]) {
        const a = (i + row * 0.15) * Math.PI / 9;
        const ca = Math.cos(a);
        const sa = Math.sin(a);
        const p = add(center, [row * 0.234, ca * 1.173, sa * 1.173]);
        block(wheel, tread, p, [0.43, 0.125, 0.286], 0.024,
          ([x, y, z]) => [x, y * ca - (z + row * x * 0.18) * sa, y * sa + (z + row * x * 0.18) * ca]);
      }
    }
  }
}

const tank = object('Tanque compartilhado', [1.27, 1.48, 2.95]);
block(tank, oxide, [1.26, 1.44, 2.97], [2.63, 1.26, 1.91], 0.18);
for (const x of [0.42, 2.13]) {
  const strap = [[x, 0.81, 1.97], [x, 1.91, 1.97], [x, 2.10, 2.17],
    [x, 2.10, 3.77], [x, 1.90, 3.98], [x, 0.84, 3.98]];
  for (let i = 1; i < strap.length; i++) beam(tank, frame, strap[i - 1], strap[i], 0.19, 0.12, 0.014);
}
const cap = object('Tampa de abastecimento', [1.32, 2.26, 3.28]);
pipe(cap, iron, [[1.32, 2.0, 3.28], [1.32, 2.19, 3.28]], 0.29, 12);
pipe(cap, brass, [[1.32, 2.15, 3.28], [1.32, 2.34, 3.28]], 0.41, 14);
pipe(cap, repair, [[1.32, 2.32, 3.28], [1.32, 2.37, 3.28]], 0.31, 14);

const letters = {
  T: [[[0, 1], [1, 1]], [[0.5, 1], [0.5, 0]]],
  A: [[[0, 0], [0, 0.72], [0.5, 1], [1, 0.72], [1, 0]], [[0, 0.45], [1, 0.45]]],
  N: [[[0, 0], [0, 1], [1, 0], [1, 1]]],
  Q: [[[0, 0], [0, 1], [1, 1], [1, 0], [0, 0]], [[0.55, 0.28], [1.12, -0.13]]],
  U: [[[0, 1], [0, 0.14], [0.15, 0], [0.85, 0], [1, 0.14], [1, 1]]],
  E: [[[1, 1], [0, 1], [0, 0], [1, 0]], [[0, 0.52], [0.78, 0.52]]],
};
for (const [index, letter] of [...'TANQUE'].entries()) {
  for (const stroke of letters[letter]) {
    const points = stroke.map(([x, y]) => [0.48 + index * 0.251 + x * 0.171, 1.30 + y * 0.30, 3.931]);
    for (let i = 1; i < points.length; i++) beam(tank, stencil, points[i - 1], points[i], 0.028, 0.012, 0.002);
  }
}

const generator = object('Gerador do campo', [-1.63, 1.50, 2.90]);
block(generator, black, [-1.63, 1.52, 2.91], [1.69, 1.43, 1.71], 0.105);
block(generator, frame, [-1.63, 2.27, 2.89], [1.63, 0.24, 1.48], 0.06);
for (let i = 0; i < 5; i++) block(generator, teal, [-1.63, 1.04 + i * 0.24, 3.78], [1.73, 0.12, 0.47], 0.037);
pipe(generator, frame, [[-2.02, 2.30, 2.64], [-2.02, 2.64, 2.64], [-2.02, 2.85, 2.87], [-2.02, 2.85, 3.09]], 0.148, 12);
pipe(generator, black, [[-0.83, 1.76, 2.87], [-0.58, 1.76, 2.87], [-0.41, 1.94, 2.78], [-0.22, 1.94, 2.77],
  [-0.02, 1.68, 2.81]], 0.094);
pipe(generator, brass, [[-0.86, 1.76, 2.87], [-0.70, 1.76, 2.87]], 0.144, 8);

const file = {
  asset: { version: '2.0', generator: 'THE EYE · Salvage Car' },
  scene: 0, scenes: [{ name: 'THE EYE · Veículo', nodes: [] }], nodes: [], meshes: [],
  materials: Object.values(palette), accessors: [], bufferViews: [], buffers: [],
  textures: [{ source: 0, sampler: 0 }], images: [],
  samplers: [{ magFilter: 9729, minFilter: 9729, wrapS: 33071, wrapT: 33071 }],
};
const chunks = [];
let byteLength = 0;
function bufferView(raw, target) {
  const index = file.bufferViews.push({ buffer: 0, byteOffset: byteLength, byteLength: raw.length, target }) - 1;
  const pad = Buffer.alloc((4 - raw.length % 4) % 4);
  chunks.push(raw, pad);
  byteLength += raw.length + pad.length;
  return index;
}
function accessor(values, components, componentType, target, bounds = false) {
  const data = componentType === 5126 ? Float32Array.from(values) : Uint16Array.from(values);
  const view = bufferView(Buffer.from(data.buffer), target);
  const types = ['SCALAR', 'VEC2', 'VEC3'];
  const entry = { bufferView: view, componentType, count: data.length / components, type: types[components - 1] };
  if (bounds) {
    entry.min = [Infinity, Infinity, Infinity];
    entry.max = [-Infinity, -Infinity, -Infinity];
    for (let i = 0; i < data.length; i++) {
      const axis = i % 3;
      entry.min[axis] = Math.min(entry.min[axis], data[i]);
      entry.max[axis] = Math.max(entry.max[axis], data[i]);
    }
  }
  return file.accessors.push(entry) - 1;
}

for (const { name, pivot, surfaces } of objects) {
  const primitives = [];
  for (const [material, triangles] of surfaces) {
    const materialIndex = Object.keys(palette).indexOf(material);
    const positions = [];
    const normals = [];
    const uvs = [];
    const indices = [];
    const vertices = new Map();
    for (const { points, normal } of triangles) {
      for (const point of points) {
        const position = sub(point, pivot);
        const key = [...position, ...normal].map(v => v.toFixed(5)).join(',');
        if (!vertices.has(key)) {
          vertices.set(key, vertices.size);
          positions.push(...position);
          normals.push(...normal);
          const major = normal.map(Math.abs).indexOf(Math.max(...normal.map(Math.abs)));
          const plane = point.filter((_, axis) => axis !== major);
          const u = 0.5 + Math.atan(plane[0] * 0.34) / Math.PI;
          const v = 0.5 + Math.atan(plane[1] * 0.34) / Math.PI;
          uvs.push((materialIndex % 4 + u) / 4, (Math.floor(materialIndex / 4) + v) / 4);
        }
        indices.push(vertices.get(key));
      }
    }
    if (vertices.size > 65535) throw new Error('Primitive exceeds 16-bit indices: ' + name);
    primitives.push({ material: materialIndex,
      attributes: { POSITION: accessor(positions, 3, 5126, 34962, true), NORMAL: accessor(normals, 3, 5126, 34962),
        TEXCOORD_0: accessor(uvs, 2, 5126, 34962) },
      indices: accessor(indices, 1, 5123, 34963) });
  }
  const mesh = file.meshes.push({ name, primitives }) - 1;
  file.scenes[0].nodes.push(file.nodes.push({ name, mesh, translation: pivot }) - 1);
}

// Embedded color atlas keeps the palette with the asset when importing it.
const atlasSize = 128;
const tileSize = atlasSize / 4;
const atlas = Buffer.alloc((atlasSize * 3 + 1) * atlasSize);
for (let y = 0; y < atlasSize; y++) {
  for (let x = 0; x < atlasSize; x++) {
    const swatch = swatches[Math.floor(y / tileSize) * 4 + Math.floor(x / tileSize)];
    const grain = ((x * 41 + y * 17 + (x * y * 7) % 19) % 9) - 4;
    const at = y * (atlasSize * 3 + 1) + 1 + x * 3;
    swatch.forEach((value, channel) => { atlas[at + channel] = Math.max(0, Math.min(255, value + grain)); });
  }
}
function pngChunk(type, bytes) {
  const data = Buffer.concat([Buffer.from(type), bytes]);
  let crc = -1;
  for (const byte of data) {
    crc ^= byte;
    for (let bit = 0; bit < 8; bit++) crc = (crc >>> 1) ^ ((crc & 1) ? 0xedb88320 : 0);
  }
  const length = Buffer.alloc(4);
  const checksum = Buffer.alloc(4);
  length.writeUInt32BE(bytes.length);
  checksum.writeUInt32BE((crc ^ -1) >>> 0);
  return Buffer.concat([length, data, checksum]);
}
const imageHeader = Buffer.alloc(13);
imageHeader.writeUInt32BE(atlasSize);
imageHeader.writeUInt32BE(atlasSize, 4);
imageHeader[8] = 8;
imageHeader[9] = 2;
const png = Buffer.concat([Buffer.from([137, 80, 78, 71, 13, 10, 26, 10]), pngChunk('IHDR', imageHeader),
  pngChunk('IDAT', deflateSync(atlas)), pngChunk('IEND', Buffer.alloc(0))]);
file.images.push({ name: 'Acabamentos do veículo', bufferView: bufferView(png), mimeType: 'image/png' });

file.buffers.push({ byteLength });
const json = Buffer.from(JSON.stringify(file));
const jsonPadded = Buffer.concat([json, Buffer.alloc((4 - json.length % 4) % 4, 0x20)]);
const bin = Buffer.concat(chunks);
const header = Buffer.alloc(12);
header.write('glTF');
header.writeUInt32LE(2, 4);
header.writeUInt32LE(28 + jsonPadded.length + bin.length, 8);
function chunk(type, data) {
  const prefix = Buffer.alloc(8);
  prefix.writeUInt32LE(data.length);
  prefix.write(type, 4);
  return [prefix, data];
}
const output = new URL('eye-salvage-car.glb', import.meta.url);
writeFileSync(output, Buffer.concat([header, ...chunk('JSON', jsonPadded), ...chunk('BIN\0', bin)]));
const triangles = objects.reduce((total, item) => total + [...item.surfaces.values()]
  .reduce((count, triangles) => count + triangles.length, 0), 0);
console.log(`${objects.length} malhas, ${triangles} triângulos`);
