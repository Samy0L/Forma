"""Transformă registrul SIRUTA (INS) în migrarea cu județele, UAT-urile și localitățile.

Sursa: „SIRUTA 2025”, https://data.gov.ro/dataset/siruta-2025 (fișierul SIRUTA_S1_2025.csv,
care e de fapt un tabel Excel), licența Creative Commons Attribution 4.0.

Folosire (doar biblioteca standard Python):
    python tool/siruta/build_siruta.py <SIRUTA_S1_2025.csv> supabase/migrations/<data>_siruta_data.sql

Rezultatul e determinist: aceeași intrare dă același fișier. Nu edita migrarea de mână.
"""

import re
import sys
import xml.etree.ElementTree as ET
import zipfile

SOURCE = 'INS, registrul SIRUTA 2025 (data.gov.ro/dataset/siruta-2025), licența CC BY 4.0'

NS = {'m': 'http://schemas.openxmlformats.org/spreadsheetml/2006/main'}

# Cuvintele de legătură rămân cu literă mică în interiorul numelui („Aiudul de Sus”).
SMALL_WORDS = {'de', 'din', 'pe', 'la', 'sub', 'lui', 'și', 'în', 'in', 'cu'}

# „GERSA II” → „Gersa II”. „Vii” (din „Apele Vii”) e un cuvânt, nu un număr.
ROMAN_NUMERALS = {'Ii', 'Iii'}

# Tipurile UAT din legenda SIRUTA.
UAT_KIND = {1: 'municipiu', 4: 'municipiu', 9: 'municipiu', 2: 'oras', 5: 'oras', 3: 'comuna'}

# Tipul localităților care sunt sectoarele Bucureștiului.
SECTOR_TIP = 6


def read_rows(path):
    archive = zipfile.ZipFile(path)
    shared = [
        ''.join(t.text or '' for t in si.iter('{%s}t' % NS['m']))
        for si in ET.fromstring(archive.read('xl/sharedStrings.xml')).findall('m:si', NS)
    ]

    def value(cell):
        v = cell.find('m:v', NS)
        if cell.get('t') == 's':
            return shared[int(v.text)]
        return v.text if v is not None else ''

    sheet = ET.fromstring(archive.read('xl/worksheets/sheet1.xml'))
    rows = []
    header = None
    for row in sheet.findall('.//m:row', NS):
        cells = {re.sub(r'\d', '', c.get('r')): value(c) for c in row.findall('m:c', NS)}
        if header is None:
            header = {col: name.strip() for col, name in cells.items()}
            continue
        rows.append({header[col]: val for col, val in cells.items() if col in header})
    return rows


def pretty(name):
    """„ALEXANDRU I.CUZA” → „Alexandru I. Cuza”, „AIUDUL DE SUS” → „Aiudul de Sus”."""
    s = ' '.join(name.split())
    s = s.replace('Ş', 'Ș').replace('ş', 'ș').replace('Ţ', 'Ț').replace('ţ', 'ț')
    s = re.sub(r'\.(?=[^\W\d_]{2})', '. ', s)
    chars = []
    for i, ch in enumerate(s.lower()):
        chars.append(ch.upper() if i == 0 or s[i - 1] in ' -.(' else ch)
    words = ''.join(chars).split(' ')
    out = []
    for i, w in enumerate(words):
        if i > 0 and w.lower() in SMALL_WORDS:
            w = w.lower()
        elif w in ROMAN_NUMERALS:
            w = w.upper()
        out.append(w)
    return ' '.join(out)


def strip_prefix(name, prefixes):
    clean = ' '.join(name.split())
    for prefix in prefixes:
        if clean.startswith(prefix):
            return clean[len(prefix):]
    return clean


def sql_text(text):
    return "'" + text.replace("'", "''") + "'"


def values_block(table, columns, rows, batch=500):
    out = []
    for start in range(0, len(rows), batch):
        chunk = rows[start:start + batch]
        out.append(f'insert into public.{table} ({", ".join(columns)}) values')
        out.append(',\n'.join('  (' + ', '.join(r) + ')' for r in chunk) + ';')
        out.append('')
    return out


def build(rows):
    counties, uats, localities = [], [], []
    by_siruta = {int(r['SIRUTA']): r for r in rows}
    for r in sorted(rows, key=lambda r: int(r['SIRUTA'])):
        siruta, level, tip = int(r['SIRUTA']), int(r['NIV']), int(r['TIP'])
        county = int(r['JUD'])
        if level == 1:
            name = strip_prefix(r['DENLOC'], ['JUDEŢUL ', 'JUDEȚUL ', 'MUNICIPIUL '])
            counties.append((county, siruta, pretty(name)))
        elif level == 2:
            if tip not in UAT_KIND:
                raise ValueError(f'UAT cu tip necunoscut: {siruta} {r["DENLOC"]} TIP={tip}')
            name = strip_prefix(r['DENLOC'], ['MUNICIPIUL ', 'ORAŞ ', 'ORAȘ '])
            uats.append((siruta, county, pretty(name), UAT_KIND[tip]))
        elif level == 3:
            parent = int(r['SIRSUP'])
            if int(by_siruta[parent]['NIV']) != 2:
                raise ValueError(f'Localitatea {siruta} nu aparține unui UAT')
            name = r['DENLOC']
            if tip == SECTOR_TIP:
                name = strip_prefix(name, ['BUCUREŞTI ', 'BUCUREȘTI '])
            localities.append((siruta, parent, pretty(name), tip))
        else:
            raise ValueError(f'Nivel necunoscut: {siruta} NIV={level}')

    counties.sort()
    lines = [
        '-- Generat de tool/siruta/build_siruta.py. Nu edita de mână.',
        f'-- Sursa: {SOURCE}.',
        f'-- {len(counties)} județe, {len(uats)} UAT-uri, {len(localities)} localități.',
        '',
    ]
    lines += values_block('counties', ['code', 'siruta', 'name'],
                          [(str(c), str(s), sql_text(n)) for c, s, n in counties])
    lines += values_block('uats', ['siruta', 'county_code', 'name', 'kind'],
                          [(str(s), str(c), sql_text(n), sql_text(k)) for s, c, n, k in uats])
    lines += values_block('localities', ['siruta', 'uat_siruta', 'name', 'tip'],
                          [(str(s), str(p), sql_text(n), str(t)) for s, p, n, t in localities])
    lines += [
        '-- Zonele de grup: un UAT (municipiu, oraș sau comună) cu toate satele lui; în București,',
        '-- fiecare sector e o zonă separată (sectoarele au coduri SIRUTA proprii).',
        'insert into public.group_areas (county_code, name, source_siruta)',
        'select u.county_code, u.name, u.siruta',
        'from public.uats u',
        'where not exists (',
        f'  select 1 from public.localities l where l.uat_siruta = u.siruta and l.tip = {SECTOR_TIP}',
        ')',
        'order by u.siruta;',
        '',
        'insert into public.group_areas (county_code, name, source_siruta)',
        "select u.county_code, u.name || ', ' || l.name, l.siruta",
        'from public.localities l',
        'join public.uats u on u.siruta = l.uat_siruta',
        f'where l.tip = {SECTOR_TIP}',
        'order by l.siruta;',
        '',
        'update public.localities l',
        'set group_area_id = a.id',
        'from public.group_areas a',
        f'where a.source_siruta = case when l.tip = {SECTOR_TIP} then l.siruta else l.uat_siruta end;',
        '',
        'alter table public.localities alter column group_area_id set not null;',
        '',
    ]
    return '\n'.join(lines)


def main():
    if len(sys.argv) != 3:
        sys.exit(__doc__)
    sql = build(read_rows(sys.argv[1]))
    with open(sys.argv[2], 'w', encoding='utf-8', newline='\n') as f:
        f.write(sql)


if __name__ == '__main__':
    main()
