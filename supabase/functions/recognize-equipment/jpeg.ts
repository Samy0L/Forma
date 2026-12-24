// Verificarea pozei din octeți, fără bibliotecă și fără decodare: doar marcajele JPEG.
//
// Telefonul trimite poza deja pregătită (`preparePhoto`: cel mult 1024 px, JPEG, fără EXIF).
// Serverul o verifică încă o dată, ca o poză cu locație sau una mare să nu ajungă la model nici
// dintr-un client modificat:
// - doar JPEG, cel mult 1,5 MB, latura lungă cel mult 1024 px;
// - fără segmente de metadate: APP1 (EXIF, XMP), APP3–APP13, APP15 și comentarii (COM). Rămân doar
//   APP0 (JFIF), APP2 (profilul de culoare) și APP14 (Adobe), care nu descriu persoana sau locul;
// - nimic după sfârșitul imaginii (EOI), ca să nu se poată ascunde date în coadă.

export const MAX_SIDE = 1024;
export const MAX_BYTES = 1_572_864;

export type JpegProblem = "too_many_bytes" | "not_jpeg" | "bad_jpeg" | "has_metadata" | "too_large";

export class JpegRejected extends Error {
  constructor(readonly problem: JpegProblem) {
    super(problem);
    this.name = "JpegRejected";
  }
}

export interface JpegSize {
  width: number;
  height: number;
}

const ALLOWED_APP = new Set([0xe0, 0xe2, 0xee]);

// Începutul unui cadru (SOF0–SOF15), fără DHT (C4), JPG (C8) și DAC (CC).
const isFrameStart = (m: number) => m >= 0xc0 && m <= 0xcf && m !== 0xc4 && m !== 0xc8 && m !== 0xcc;

const bad = () => new JpegRejected("bad_jpeg");

export function inspectJpeg(b: Uint8Array): JpegSize {
  if (b.length > MAX_BYTES) throw new JpegRejected("too_many_bytes");
  if (b.length < 4 || b[0] !== 0xff || b[1] !== 0xd8) throw new JpegRejected("not_jpeg");

  let i = 2;
  let size: JpegSize | null = null;
  let scanned = false;
  for (;;) {
    if (i >= b.length || b[i] !== 0xff) throw bad();
    while (i < b.length && b[i] === 0xff) i++;
    if (i >= b.length) throw bad();
    const marker = b[i++];

    if (marker === 0xd9) {
      if (!size || !scanned || i !== b.length) throw bad();
      return size;
    }
    // Marcajele fără lungime nu au voie aici (RST apare doar în datele unei scanări).
    if (marker === 0x00 || marker === 0x01 || marker === 0xd8 || (marker >= 0xd0 && marker <= 0xd7)) throw bad();

    if (i + 2 > b.length) throw bad();
    const length = (b[i] << 8) | b[i + 1];
    if (length < 2 || i + length > b.length) throw bad();
    const payload = i + 2;

    if ((marker >= 0xe0 && marker <= 0xef && !ALLOWED_APP.has(marker)) || marker === 0xfe) {
      throw new JpegRejected("has_metadata");
    }
    if (isFrameStart(marker)) {
      if (length < 8) throw bad();
      const height = (b[payload + 1] << 8) | b[payload + 2];
      const width = (b[payload + 3] << 8) | b[payload + 4];
      if (!width || !height) throw bad();
      if (Math.max(width, height) > MAX_SIDE) throw new JpegRejected("too_large");
      size = { width, height };
    }
    i += length;

    if (marker === 0xda) {
      // Datele scanării: se sar până la următorul marcaj adevărat (nu FF00, nu RST).
      if (!size) throw bad();
      scanned = true;
      for (;;) {
        if (i + 1 >= b.length) throw bad();
        if (b[i] === 0xff) {
          const next = b[i + 1];
          if (next === 0x00 || (next >= 0xd0 && next <= 0xd7)) {
            i += 2;
            continue;
          }
          if (next !== 0xff) break;
        }
        i++;
      }
    }
  }
}
