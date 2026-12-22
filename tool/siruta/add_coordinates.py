"""Fișierul cu localitățile și coordonatele lor, inclus în aplicație (assets/data/localities.tsv).

Telefonul îl folosește la „Folosește locația aproximativă”: calculează local cele mai apropiate
localități. Coordonatele nu pleacă de pe telefon; pe server ajunge doar localitatea aleasă.

Surse:
- numele, comunele / orașele și județele: migrarea generată de build_siruta.py (INS, registrul
  SIRUTA 2025, licența CC BY 4.0);
- coordonatele: Wikidata, codul SIRUTA (P843) cu coordonatele (P625), licența CC0. Descărcare:

    curl -G https://query.wikidata.org/sparql -H "Accept: text/csv" \
      --data-urlencode "query=SELECT ?siruta ?coord WHERE { ?item wdt:P843 ?siruta . ?item wdt:P625 ?coord . }" \
      -o siruta_coords.csv

Folosire (doar biblioteca standard Python):
    python -I tool/siruta/add_coordinates.py supabase/migrations/20261222120100_siruta_data.sql \
      siruta_coords.csv assets/data/localities.tsv

Formatul (UTF-8, câmpuri separate prin tab, câte un rând pe înregistrare):
    C  <cod județ>  <nume>
    U  <siruta UAT>  <cod județ>  <m | o | c>  <nume>        (municipiu, oraș, comună)
    L  <siruta>  <siruta UAT>  <latitudine>  <longitudine>  <nume>
Localitățile fără coordonate în Wikidata lipsesc din fișier (se aleg doar prin căutare). Când un
cod are mai multe puncte, se ia cel mai apropiat de
comuna sau orașul din care face parte localitatea. Rezultatul e determinist: aceeași intrare dă același
fișier. Nu edita fișierul de mână.
"""

import csv
import math
import re
import sys

KIND = {'municipiu': 'm', 'oras': 'o', 'comuna': 'c'}

# Un dreptunghi care cuprinde România: un punct în afara lui e o greșeală în Wikidata.
LAT_RANGE = (43.5, 48.4)
LON_RANGE = (20.2, 29.8)

COUNTY = re.compile(r"^\s*\((\d+), (\d+), '((?:[^']|'')*)'\)[,;]$")
UAT = re.compile(r"^\s*\((\d+), (\d+), '((?:[^']|'')*)', '([a-z]+)'\)[,;]$")
LOCALITY = re.compile(r"^\s*\((\d+), (\d+), '((?:[^']|'')*)', (\d+)\)[,;]$")
POINT = re.compile(r'^Point\(([-0-9.eE]+) ([-0-9.eE]+)\)$')


def read_siruta(path):
    counties, uats, localities = {}, {}, {}
    section = None
    with open(path, encoding='utf-8') as source:
        for line in source:
            if line.startswith('insert into public.counties'):
                section = 'counties'
                continue
            if line.startswith('insert into public.uats'):
                section = 'uats'
                continue
            if line.startswith('insert into public.localities'):
                section = 'localities'
                continue
            if section == 'counties' and (m := COUNTY.match(line)):
                counties[int(m[1])] = m[3].replace("''", "'")
            elif section == 'uats' and (m := UAT.match(line)):
                uats[int(m[1])] = (int(m[2]), KIND[m[4]], m[3].replace("''", "'"))
            elif section == 'localities' and (m := LOCALITY.match(line)):
                localities[int(m[1])] = (int(m[2]), m[3].replace("''", "'"))
    return counties, uats, localities


def read_points(path):
    points = {}
    with open(path, encoding='utf-8', newline='') as source:
        for row in csv.DictReader(source):
            code = row['siruta'].strip()
            m = POINT.match(row['coord'].strip())
            if not code.isdigit() or not m:
                continue
            lon, lat = float(m[1]), float(m[2])
            points.setdefault(int(code), []).append((lat, lon))
    return points


def km(a, b):
    lat = math.radians((a[0] + b[0]) / 2)
    dx = math.radians(b[1] - a[1]) * math.cos(lat)
    dy = math.radians(b[0] - a[0])
    return 6371 * math.hypot(dx, dy)


def main(siruta_sql, coords_csv, output):
    sys.stdout.reconfigure(encoding='utf-8')
    counties, uats, localities = read_siruta(siruta_sql)
    points = read_points(coords_csv)
    if len(counties) != 42 or len(uats) < 3000 or len(localities) < 13000:
        sys.exit(f'Datele SIRUTA par incomplete: {len(counties)} județe, {len(uats)} UAT-uri, '
                 f'{len(localities)} localități.')

    def inside(p):
        return LAT_RANGE[0] <= p[0] <= LAT_RANGE[1] and LON_RANGE[0] <= p[1] <= LON_RANGE[1]

    def mean(found):
        return (sum(p[0] for p in found) / len(found), sum(p[1] for p in found) / len(found))

    rows, missing, outside, chosen, far_from_uat = [], [], [], [], []
    for code in sorted(localities):
        uat, name = localities[code]
        found = [p for p in points.get(code, []) if inside(p)]
        if len(found) < len(points.get(code, [])):
            outside.append(code)
        if not found:
            missing.append(code)
            continue
        # Punctul comunei / orașului (are și el cod SIRUTA în Wikidata): reperul pentru verificări.
        reference = [p for p in points.get(uat, []) if inside(p)]
        if len(found) == 1:
            point = found[0]
        elif reference:
            # Mai multe puncte (de ex. două sate cu același nume, unul cu codul greșit): cel mai
            # apropiat de comuna / orașul din care face parte localitatea.
            point = min(found, key=lambda p: km(mean(reference), p))
            chosen.append(code)
        else:
            point = mean(found)
            chosen.append(code)
        if reference and km(mean(reference), point) > 30:
            far_from_uat.append((code, name, round(km(mean(reference), point))))
        rows.append(f'L\t{code}\t{uat}\t{point[0]:.4f}\t{point[1]:.4f}\t{name}')

    used_uats = sorted({localities[int(r.split('\t')[1])][0] for r in rows})
    used_counties = sorted({uats[u][0] for u in used_uats})
    with open(output, 'w', encoding='utf-8', newline='\n') as out:
        out.write('# Generat de tool/siruta/add_coordinates.py. Nu edita de mână.\n')
        out.write('# Localitățile: INS, registrul SIRUTA 2025, CC BY 4.0. Coordonatele: Wikidata (P843, P625), CC0.\n')
        for code in used_counties:
            out.write(f'C\t{code}\t{counties[code]}\n')
        for code in used_uats:
            county, kind, name = uats[code]
            out.write(f'U\t{code}\t{county}\t{kind}\t{name}\n')
        for row in rows:
            out.write(row + '\n')

    print(f'{len(rows)} localități cu coordonate din {len(localities)}; {len(used_uats)} UAT-uri, '
          f'{len(used_counties)} județe.')
    print(f'Fără coordonate (doar prin căutare): {", ".join(f"{c} {localities[c][1]}" for c in missing) or "niciuna"}.')
    print(f'Puncte în afara României, ignorate: {", ".join(map(str, outside)) or "niciunul"}.')
    print(f'Coduri cu mai multe puncte (ales cel mai apropiat de comună / oraș): {len(chosen)}.')
    print(f'Localități la peste 30 km de comuna / orașul lor (de verificat): {far_from_uat or "niciuna"}.')


if __name__ == '__main__':
    if len(sys.argv) != 4:
        sys.exit(__doc__)
    main(*sys.argv[1:])
