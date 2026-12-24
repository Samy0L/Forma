import { deepStrictEqual, equal, throws } from "node:assert/strict";

import { inspectJpeg, JpegRejected, MAX_BYTES } from "./jpeg.ts";

const testdata = new URL("./testdata/", import.meta.url);

function segment(marker: number, payload: number[]): number[] {
  const length = payload.length + 2;
  return [0xff, marker, length >> 8, length & 0xff, ...payload];
}

/** Un JPEG minim, doar cu marcajele pe care le citește verificarea (fără pixeli adevărați). */
function jpeg(
  {
    width = 640,
    height = 480,
    extra = [] as number[][],
    scan = [0x12, 0xff, 0x00, 0x34, 0xff, 0xd0, 0x56],
    tail = [] as number[],
  } = {},
): Uint8Array {
  return new Uint8Array([
    0xff,
    0xd8,
    ...segment(0xe0, [0x4a, 0x46, 0x49, 0x46, 0x00, 1, 1, 0, 0, 1, 0, 1, 0, 0]),
    ...extra.flat(),
    ...segment(0xdb, new Array(65).fill(1)),
    ...segment(0xc0, [8, height >> 8, height & 0xff, width >> 8, width & 0xff, 1, 1, 0x11, 0]),
    ...segment(0xc4, [0, ...new Array(16).fill(0)]),
    ...segment(0xda, [1, 1, 0, 0, 63, 0]),
    ...scan,
    0xff,
    0xd9,
    ...tail,
  ]);
}

function rejected(bytes: Uint8Array, problem: string) {
  throws(() => inspectJpeg(bytes), (e: unknown) => e instanceof JpegRejected && e.problem === problem);
}

Deno.test("poza pregătită de aplicație (preparePhoto, 1024 px) trece", async () => {
  const bytes = await Deno.readFile(new URL("prepared_by_app.jpg", testdata));
  deepStrictEqual(inspectJpeg(bytes), { width: 1024, height: 51 });
});

Deno.test("o poză cu EXIF, scrisă de aceeași bibliotecă, e refuzată", async () => {
  rejected(await Deno.readFile(new URL("with_exif.jpg", testdata)), "has_metadata");
});

Deno.test("JPEG-ul minim trece; dimensiunile se citesc din cadru", () => {
  deepStrictEqual(inspectJpeg(jpeg({ width: 1024, height: 768 })), { width: 1024, height: 768 });
  deepStrictEqual(inspectJpeg(jpeg({ width: 300, height: 1024 })), { width: 300, height: 1024 });
});

Deno.test("peste 1024 px pe orice latură: refuzat", () => {
  rejected(jpeg({ width: 1025, height: 10 }), "too_large");
  rejected(jpeg({ width: 10, height: 4000 }), "too_large");
});

Deno.test("metadatele sunt refuzate oriunde apar, chiar și după scanare", () => {
  const exif = segment(0xe1, [0x45, 0x78, 0x69, 0x66, 0, 0, 1, 2]);
  rejected(jpeg({ extra: [exif] }), "has_metadata");
  rejected(jpeg({ extra: [segment(0xed, [1, 2, 3])] }), "has_metadata"); // APP13, IPTC
  rejected(jpeg({ extra: [segment(0xfe, [0x47, 0x50, 0x53])] }), "has_metadata"); // comentariu
  const scanThenExif = [0x12, 0x34, ...exif, ...segment(0xda, [1, 1, 0, 0, 63, 0]), 0x56];
  rejected(jpeg({ scan: scanThenExif }), "has_metadata");
});

Deno.test("profilul de culoare (APP2) și Adobe (APP14) sunt permise", () => {
  equal(inspectJpeg(jpeg({ extra: [segment(0xe2, [1, 2]), segment(0xee, [3, 4])] })).width, 640);
});

Deno.test("date după sfârșitul imaginii: refuzat", () => {
  rejected(jpeg({ tail: [0x00] }), "bad_jpeg");
  rejected(jpeg({ tail: [0xff, 0xd8, 0xff, 0xd9] }), "bad_jpeg");
});

Deno.test("nu e JPEG, e tăiat sau e prea mare: refuzat", () => {
  rejected(new TextEncoder().encode("\x89PNG\r\n\x1a\n...."), "not_jpeg");
  rejected(new Uint8Array([0xff, 0xd8]), "not_jpeg");
  const whole = jpeg();
  rejected(whole.subarray(0, whole.length - 2), "bad_jpeg");
  rejected(whole.subarray(0, 30), "bad_jpeg");
  rejected(new Uint8Array([0xff, 0xd8, 0xff, 0xd9]), "bad_jpeg");
  rejected(new Uint8Array(MAX_BYTES + 1), "too_many_bytes");
});
