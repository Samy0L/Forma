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
// - web/: favicon-ul panoului (SVG, plus PNG 32 și 16) și iconițele din manifest (192, 512, maskable).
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
