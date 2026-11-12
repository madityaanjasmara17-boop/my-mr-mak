// Removes a plain background from a character image and trims it, on a canvas.
import { keyOut, opaqueBox } from './keying.js';

export async function cutout(source, { maxSide = 1400 } = {}) {
  const scale = Math.min(1, maxSide / Math.max(source.width, source.height));
  const width = Math.round(source.width * scale), height = Math.round(source.height * scale);
  const canvas = new OffscreenCanvas(width, height);
  const context = canvas.getContext('2d', { willReadFrequently: true });
  context.drawImage(source, 0, 0, width, height);
  const image = context.getImageData(0, 0, width, height);
  const data = image.data;

  // An image that already has a transparent border is only trimmed.
  let clear = 0, count = 0;
  for (let x = 0; x < width; x += 2) { count += 2; if (data[x * 4 + 3] < 20) clear++; if (data[((height - 1) * width + x) * 4 + 3] < 20) clear++; }
  if (clear <= count * 0.6) keyOut(data, width, height);

  const box = opaqueBox(data, width, height);
  if (!box) throw new Error('Nothing is left after removing the background. Use an image with a plain background.');
  const margin = 4;
  const left = Math.max(0, box.left - margin), upper = Math.max(0, box.upper - margin);
  const right = Math.min(width - 1, box.right + margin), lower = Math.min(height - 1, box.lower + margin);
  context.putImageData(image, 0, 0);
  const trimmed = new OffscreenCanvas(right - left + 1, lower - upper + 1);
  trimmed.getContext('2d').drawImage(canvas, left, upper, trimmed.width, trimmed.height, 0, 0, trimmed.width, trimmed.height);
  return { blob: await trimmed.convertToBlob({ type: 'image/png' }), width: trimmed.width, height: trimmed.height };
}

// Where the character stands in an image (height, feet line, centre), for clips
// that carry no measurements of their own.
export function measure(source, sourceWidth, sourceHeight) {
  const scale = Math.min(1, 240 / Math.max(sourceWidth, sourceHeight));
  const width = Math.max(1, Math.round(sourceWidth * scale)), height = Math.max(1, Math.round(sourceHeight * scale));
  const canvas = new OffscreenCanvas(width, height);
  const context = canvas.getContext('2d', { willReadFrequently: true });
  context.drawImage(source, 0, 0, width, height);
  const box = opaqueBox(context.getImageData(0, 0, width, height).data, width, height, 40);
  if (!box) return { charH: sourceHeight, footY: sourceHeight, centerX: sourceWidth / 2 };
  return { charH: (box.lower - box.upper + 1) / scale, footY: (box.lower + 1) / scale, centerX: (box.left + box.right + 1) / 2 / scale };
}
