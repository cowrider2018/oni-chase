/*
 * PNG files, read and written with zlib alone, no packages.
 */
'use strict';
const fs = require('fs');
const path = require('path');
const zlib = require('zlib');

// A PNG as rows of grey levels (null for white): 8-bit RGB or RGBA, not
// interlaced, as the pictures are drawn. Only zlib, no packages.
function readPng(file) {
  const buf = fs.readFileSync(file);
  let p = 8, w, h, type, idat = [];
  while (p < buf.length) {
    const len = buf.readUInt32BE(p), kind = buf.toString('latin1', p + 4, p + 8), d = buf.subarray(p + 8, p + 8 + len);
    if (kind === 'IHDR') {
      w = d.readUInt32BE(0); h = d.readUInt32BE(4); type = d[9];
      if (d[8] !== 8 || (type !== 2 && type !== 6) || d[12] !== 0) throw new Error(file + ': not 8-bit RGB(A), non-interlaced');
    } else if (kind === 'IDAT') idat.push(d);
    p += 12 + len;
  }
  const bpp = type === 6 ? 4 : 3, raw = zlib.inflateSync(Buffer.concat(idat)), stride = w * bpp;
  const out = Buffer.alloc(h * stride);
  for (let y = 0; y < h; y++) {
    const f = raw[y * (stride + 1)], src = y * (stride + 1) + 1, dst = y * stride;
    for (let i = 0; i < stride; i++) {
      const a = i >= bpp ? out[dst + i - bpp] : 0, b = y ? out[dst + i - stride] : 0, c = i >= bpp && y ? out[dst + i - stride - bpp] : 0;
      const x = raw[src + i];
      let v;
      if (f === 0) v = x; else if (f === 1) v = x + a; else if (f === 2) v = x + b; else if (f === 3) v = x + ((a + b) >> 1);
      else { const pa = Math.abs(b - c), pb = Math.abs(a - c), pc = Math.abs(a + b - 2 * c); v = x + (pa <= pb && pa <= pc ? a : pb <= pc ? b : c); }
      out[dst + i] = v & 255;
    }
  }
  const rows = [];
  for (let y = 0; y < h; y++) {
    const r = [];
    for (let x = 0; x < w; x++) {
      const o = y * stride + x * bpp, [R, G, B] = [out[o], out[o + 1], out[o + 2]];
      if (bpp === 4 && out[o + 3] === 0) { r.push(null); continue; }
      if (R !== G || G !== B) throw new Error(`${path.basename(file)}: pixel ${x},${y} is not grey`);
      r.push(R === 255 ? null : R);
    }
    rows.push(r);
  }
  return { w, h, rows };
}

const CRC = Array.from({ length: 256 }, (_, n) => {
  for (let k = 0; k < 8; k++) n = n & 1 ? 0xedb88320 ^ (n >>> 1) : n >>> 1;
  return n >>> 0;
});

function chunk(kind, data) {
  const body = Buffer.concat([Buffer.from(kind, 'latin1'), data]);
  let c = ~0;
  for (const x of body) c = CRC[(c ^ x) & 255] ^ (c >>> 8);
  const len = Buffer.alloc(4), sum = Buffer.alloc(4);
  len.writeUInt32BE(data.length);
  sum.writeUInt32BE(~c >>> 0);
  return Buffer.concat([len, body, sum]);
}

// Writes rows of '#rrggbb' cells (null for clear) as a w by h picture, each
// cell a solid block. With no clear cell the file is RGB, else RGBA.
function writePng(file, rows, w, h) {
  const bpp = rows.some((r) => r.includes(null)) ? 4 : 3;
  const raw = Buffer.alloc(h * (1 + w * bpp));
  let o = 0;
  for (let y = 0; y < h; y++) {
    const row = rows[Math.floor((y + 0.5) * rows.length / h)];
    const px = row.map((c) => (c ? [1, 3, 5].map((i) => parseInt(c.slice(i, i + 2), 16)).concat(255) : [0, 0, 0, 0]));
    raw[o++] = 0;
    for (let x = 0; x < w; x++) {
      const c = px[Math.floor((x + 0.5) * row.length / w)];
      for (let i = 0; i < bpp; i++) raw[o++] = c[i];
    }
  }
  const head = Buffer.alloc(13);
  head.writeUInt32BE(w, 0);
  head.writeUInt32BE(h, 4);
  head[8] = 8;
  head[9] = bpp === 4 ? 6 : 2;
  fs.writeFileSync(file, Buffer.concat([Buffer.from([137, 80, 78, 71, 13, 10, 26, 10]),
    chunk('IHDR', head), chunk('IDAT', zlib.deflateSync(raw, { level: 9 })), chunk('IEND', Buffer.alloc(0))]));
}

module.exports = { readPng, writePng };
