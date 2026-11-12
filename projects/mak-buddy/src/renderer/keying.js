// Background removal on raw RGBA pixels, shared by the app (cutout.js) and the
// GIF tool (tools/make-gif.mjs). No canvas, no AI model.
//
// The background is found by flooding in from the image border, but only through
// areas a few pixels wide: white lace next to a white background is closed off by
// its thin outline, so the flood does not leak into the clothes. Green screen
// spill on the edge is pulled back toward the neighbouring colours.

export function borderColour(data, width, height) {
  const reds = [], greens = [], blues = [];
  const take = (x, y) => { const i = (y * width + x) * 4; reds.push(data[i]); greens.push(data[i + 1]); blues.push(data[i + 2]); };
  for (let x = 0; x < width; x += 3) { take(x, 0); take(x, height - 1); }
  for (let y = 0; y < height; y += 3) { take(0, y); take(width - 1, y); }
  const median = list => list.sort((a, b) => a - b)[list.length >> 1];
  return [median(reds), median(greens), median(blues)];
}

// Minimum over a (2r+1) square, as two passes.
function erode(mask, width, height, radius) {
  const pass = new Uint8Array(mask.length), out = new Uint8Array(mask.length);
  for (let y = 0; y < height; y++) for (let x = 0; x < width; x++) {
    let value = 1;
    for (let k = -radius; k <= radius && value; k++) { const xx = x + k; if (xx >= 0 && xx < width) value = mask[y * width + xx]; }
    pass[y * width + x] = value;
  }
  for (let y = 0; y < height; y++) for (let x = 0; x < width; x++) {
    let value = 1;
    for (let k = -radius; k <= radius && value; k++) { const yy = y + k; if (yy >= 0 && yy < height) value = pass[yy * width + x]; }
    out[y * width + x] = value;
  }
  return out;
}

// Clears the background of `data` in place. `key` is the background colour
// (found from the border when not given). Returns the key used.
export function keyOut(data, width, height, { key, tolerance = 30, core = 2, flood = true } = {}) {
  const [br, bg, bb] = key || borderColour(data, width, height);
  const total = width * height;
  const greenScreen = bg > 120 && bg > br * 1.4 && bg > bb * 1.4;
  const distance = new Uint8Array(total), like = new Uint8Array(total);
  for (let i = 0; i < total; i++) {
    const p = i * 4;
    let d = Math.max(Math.abs(data[p] - br), Math.abs(data[p + 1] - bg), Math.abs(data[p + 2] - bb));
    // On a green screen any strongly green pixel counts as background.
    if (greenScreen) { const excess = data[p + 1] - Math.max(data[p], data[p + 2]); if (excess > 70) d = Math.min(d, tolerance - 1); }
    distance[i] = Math.min(255, d); like[i] = d <= tolerance ? 1 : 0;
  }

  // A green screen colour never appears on the character (the skill forbids green
  // in her design), so it is keyed everywhere: gaps between hair strands too.
  let background;
  if (flood && !greenScreen) {
    const inner = core > 0 ? erode(like, width, height, core) : like;
    const reached = new Uint8Array(total), stack = new Int32Array(total);
    let top = 0;
    const seed = i => { if (inner[i] && !reached[i]) { reached[i] = 1; stack[top++] = i; } };
    for (let x = 0; x < width; x++) { seed(x); seed((height - 1) * width + x); }
    for (let y = 0; y < height; y++) { seed(y * width); seed(y * width + width - 1); }
    while (top) {
      const i = stack[--top], x = i % width;
      if (x > 0) seed(i - 1);
      if (x < width - 1) seed(i + 1);
      if (i >= width) seed(i - width);
      if (i < total - width) seed(i + width);
    }
    // Grow back over the rim the erosion took off.
    background = reached;
    for (let step = 0; step < core + 1; step++) {
      const next = background.slice();
      for (let y = 0; y < height; y++) for (let x = 0; x < width; x++) {
        const i = y * width + x;
        if (next[i] || !like[i]) continue;
        if ((x > 0 && background[i - 1]) || (x < width - 1 && background[i + 1]) || (y > 0 && background[i - width]) || (y < height - 1 && background[i + width])) next[i] = 1;
      }
      background = next;
    }
  } else background = like;

  for (let y = 0; y < height; y++) for (let x = 0; x < width; x++) {
    const i = y * width + x, p = i * 4;
    if (background[i]) { data[p + 3] = 0; continue; }
    const edge = (x > 0 && background[i - 1]) || (x < width - 1 && background[i + 1]) || (y > 0 && background[i - width]) || (y < height - 1 && background[i + width]);
    if (greenScreen) {
      // Spill: green above the brighter of red and blue is the screen showing through.
      const cap = Math.max(data[p], data[p + 2]);
      if (data[p + 1] > cap) data[p + 1] = cap;
    }
    if (!edge) continue;
    const alpha = Math.min(1, distance[i] / (tolerance * 2.4));
    if (alpha >= 1) continue;
    const a = Math.max(alpha, 0.12);
    if (!greenScreen) {
      data[p] = Math.max(0, Math.min(255, (data[p] - (1 - a) * br) / a));
      data[p + 1] = Math.max(0, Math.min(255, (data[p + 1] - (1 - a) * bg) / a));
      data[p + 2] = Math.max(0, Math.min(255, (data[p + 2] - (1 - a) * bb) / a));
    }
    data[p + 3] = Math.round(a * 255);
  }
  return [br, bg, bb];
}

// Clears small opaque islands that are not part of her: a video watermark,
// noise in the screen. Anything smaller than `ratio` of the largest island goes.
export function removeSpecks(data, width, height, { ratio = 0.015, minimum = 40, threshold = 24 } = {}) {
  const total = width * height, label = new Int32Array(total), stack = new Int32Array(total), sizes = [0];
  for (let start = 0; start < total; start++) {
    if (label[start] || data[start * 4 + 3] <= threshold) continue;
    const id = sizes.length; let top = 0, size = 0;
    label[start] = id; stack[top++] = start;
    while (top) {
      const i = stack[--top], x = i % width; size++;
      const visit = j => { if (!label[j] && data[j * 4 + 3] > threshold) { label[j] = id; stack[top++] = j; } };
      if (x > 0) visit(i - 1);
      if (x < width - 1) visit(i + 1);
      if (i >= width) visit(i - width);
      if (i < total - width) visit(i + width);
    }
    sizes.push(size);
  }
  const keep = Math.max(minimum, Math.max(...sizes) * ratio);
  for (let i = 0; i < total; i++) if (label[i] && sizes[label[i]] < keep) data[i * 4 + 3] = 0;
}

// The box around everything with alpha above `threshold`, or null when empty.
export function opaqueBox(data, width, height, threshold = 24) {
  let left = width, right = -1, upper = height, lower = -1;
  for (let y = 0; y < height; y++) for (let x = 0; x < width; x++) {
    if (data[(y * width + x) * 4 + 3] > threshold) { if (x < left) left = x; if (x > right) right = x; if (y < upper) upper = y; if (y > lower) lower = y; }
  }
  return right < left ? null : { left, right, upper, lower };
}
