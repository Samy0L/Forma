// Iconița Forma: PNG-urile din SVG-urile din `design/iconita/` (Etapa 12A, Identitate.dc.html).
//
// Rulare, din rădăcina repo-ului (Deno vine cu `npm install`, ca la testele funcțiilor; prima rulare
// descarcă `resvg` de pe npm):
//   npm run icons
//   dart run flutter_launcher_icons
//   git checkout ios/Runner.xcodeproj/project.pbxproj
// (flutter_launcher_icons 0.14.4 strică în proiectul iOS setarea
// ASSETCATALOG_COMPILER_GENERATE_SWIFT_ASSET_SYMBOL_EXTENSIONS; test/app/app_icon_test.dart o verifică.)
//
// Scrie:
// - design/iconita/png/: sursele pentru flutter_launcher_icons (iOS 1024 opac, Android adaptiv,
//   monocrom și iconița veche, rotunjită, pentru Android 7);
// - web/: favicon-ul panoului (SVG, plus PNG 32 și 16) și iconițele din manifest (192, 512, maskable);
// - android/app/src/main/res/drawable-*/ic_stat_forma.png: iconița din bara de stare a notificărilor
//   (Etapa 12J), silueta din `android-monochrome.svg`, albă pe transparent, 24 dp în 5 densități.
//
// `resvg` (WebAssembly, fără binare native) desenează SVG-ul exact; e doar o unealtă de dezvoltare
// și nu intră în aplicație.
import { initWasm, Resvg } from "npm:@resvg/resvg-wasm@2.6.2";

await initWasm(await Deno.readFile(new URL(import.meta.resolve("npm:@resvg/resvg-wasm@2.6.2/index_bg.wasm"))));

const source = (name: string) => Deno.readTextFileSync(`design/iconita/${name}`);

function png(svg: string, size: number): Uint8Array {
  const resvg = new Resvg(svg, { fitTo: { mode: "width", value: size }, background: "rgba(0,0,0,0)" });
  return resvg.render().asPng();
}

function write(path: string, data: Uint8Array | string) {
  if (typeof data === "string") Deno.writeTextFileSync(path, data);
  else Deno.writeFileSync(path, data);
  console.log(path);
}

const store = source("iconita-1024.svg");
const foreground = source("android-foreground.svg");
const monochrome = source("android-monochrome.svg");
const rounded = source("favicon.svg");

// Pentru „maskable” (manifestul web): fundalul lime pe toată suprafața, litera din zona sigură a
// iconiței adaptive Android (aceeași geometrie, pe 108).
const maskable = foreground.replace(/(<svg[^>]*>)/, '$1<rect width="108" height="108" fill="#D6F84A"/>');

// Iconița notificărilor: aceeași siluetă, fără zona sigură a iconiței adaptive (litera ar fi ieșit de
// ~10 dp din 24). Pânza se decupează pe conturul literei, cu marginea de 2 dp din ghidul Android
// (zona vie 20 × 20 dp), centrată; Android folosește doar transparența, deci silueta e albă.
function notificationIcon(svg: string): string {
  const shapes = svg.match(/<g[^>]*>([\s\S]*)<\/g>/)![1].replaceAll(/fill="#[0-9A-Fa-f]{6}"/g, 'fill="#FFFFFF"');
  // Conturul literei, în coordonatele interioare (0–100): bara F (28–72 × 22–78) și punctul (69, 51.5, r 6).
  const [left, top, right, bottom] = [28, 22, 75, 78];
  const side = Math.max(right - left, bottom - top) * 24 / 20;
  const x = (left + right) / 2 - side / 2;
  const y = (top + bottom) / 2 - side / 2;
  return `<svg xmlns="http://www.w3.org/2000/svg" width="96" height="96" viewBox="${x} ${y} ${side} ${side}">${shapes}</svg>`;
}

const statusBar = notificationIcon(monochrome);
const densities: Record<string, number> = { mdpi: 24, hdpi: 36, xhdpi: 48, xxhdpi: 72, xxxhdpi: 96 };
for (const [density, size] of Object.entries(densities)) {
  Deno.mkdirSync(`android/app/src/main/res/drawable-${density}`, { recursive: true });
  write(`android/app/src/main/res/drawable-${density}/ic_stat_forma.png`, png(statusBar, size));
}

Deno.mkdirSync("design/iconita/png", { recursive: true });
write("design/iconita/png/iconita-1024.png", png(store, 1024));
write("design/iconita/png/android-foreground.png", png(foreground, 432));
write("design/iconita/png/android-monochrome.png", png(monochrome, 432));
write("design/iconita/png/android-legacy.png", png(rounded, 1024));

write("web/favicon.svg", rounded);
write("web/favicon.png", png(rounded, 32));
write("web/favicon-16.png", png(rounded, 16));
write("web/icons/Icon-192.png", png(rounded, 192));
write("web/icons/Icon-512.png", png(rounded, 512));
write("web/icons/Icon-maskable-192.png", png(maskable, 192));
write("web/icons/Icon-maskable-512.png", png(maskable, 512));
