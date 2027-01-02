"""Construiește setul de bază de alimente (assets/data/foods.json) din fișierele USDA FoodData Central.

Sursa: U.S. Department of Agriculture, Agricultural Research Service, FoodData Central
(https://fdc.nal.usda.gov), domeniu public (CC0 1.0). Fișierele se descarcă de mână, ca .zip, de la
https://fdc.nal.usda.gov/download-datasets (nu se dezarhivează și nu intră în git):
    FoodData_Central_sr_legacy_food_csv_2018-04.zip       alimentele simple (SR Legacy)
    FoodData_Central_survey_food_json_2024-10-31.zip      mâncărurile gătite (FNDDS)

Folosire (doar biblioteca standard Python):
    python -I tool/foods/build_foods.py <sr_legacy.zip> <survey.zip> assets/data/foods.json
    python -I tool/foods/build_foods.py <sr_legacy.zip> <survey.zip> --search "rice, white"

Ce alimente intră, cu numele ro/en și unitățile ușoare, scrie în foods.txt (formatul, la începutul lui).
Valorile la 100 g vin doar din USDA. Fiecare intrare e verificată (vezi `check_food`); la prima problemă
fișierul nu se mai scrie și se afișează toate problemele. Aceeași intrare dă același fișier: nu edita
foods.json de mână.
"""

import csv
import difflib
import io
import json
import pathlib
import re
import sys
import zipfile

# În ordinea din aplicație (`FoodUnit`); gramele merg la toate și nu se scriu.
UNITS = ('piece', 'slice', 'tablespoon', 'teaspoon', 'cup')
MAX_GRAMS = 2000  # Food.maxGrams: o unitate mai grea n-ar putea fi adăugată.
MIN_FOODS = 200
COMMON = range(8, 41)  # Câte apar în listă fără căutare.

# Id-ul nutrientului în FoodData Central → numele de aici; în paranteză, numărul vechi (FNDDS).
NUTRIENTS = {1008: 'kcal', 1003: 'protein', 1004: 'fat', 1005: 'carbs', 1079: 'fibre', 1018: 'alcohol'}
REQUIRED = ('kcal', 'protein', 'fat', 'carbs')

SUFFIX = re.compile(r"\s*\(Includes foods for USDA's Food Distribution Program\)\s*$", re.IGNORECASE)


class Problems(Exception):
    """Toate problemele găsite, câte una pe rând."""


def normal(description):
    return ' '.join(SUFFIX.sub('', description).split()).lower()


# Fișierele USDA ------------------------------------------------------------------------------------


def member(archive, name):
    """Fișierul [name] din arhivă, în orice folder ar fi."""
    found = [n for n in archive.namelist() if n.rsplit('/', 1)[-1] == name]
    if len(found) != 1:
        raise Problems(f'{name}: {len(found)} potriviri în arhivă, se aștepta una')
    return found[0]


def csv_rows(archive, name):
    with archive.open(member(archive, name)) as raw:
        yield from csv.DictReader(io.TextIOWrapper(raw, encoding='utf-8-sig', newline=''))


def read_sr_legacy(path):
    """Descrierea (normalizată) → {'description', 'per100g', 'portions'}."""
    with zipfile.ZipFile(path) as archive:
        foods = {
            row['fdc_id']: {'description': row['description'], 'per100g': {}, 'portions': []}
            for row in csv_rows(archive, 'food.csv')
            if row['data_type'] == 'sr_legacy_food'
        }
        for row in csv_rows(archive, 'food_nutrient.csv'):
            name = NUTRIENTS.get(int(row['nutrient_id']))
            if name and row['fdc_id'] in foods and row['amount']:
                foods[row['fdc_id']]['per100g'][name] = float(row['amount'])
        for row in csv_rows(archive, 'food_portion.csv'):
            if row['fdc_id'] in foods and row['gram_weight']:
                amount = float(row['amount'] or 1) or 1
                text = ' '.join(filter(None, (row.get('portion_description'), row.get('modifier'))))
                foods[row['fdc_id']]['portions'].append((text, float(row['gram_weight']) / amount))
        # Factorii de calorii ai fiecărui aliment (proteine, grăsimi, carbohidrați), unde USDA îi dă.
        owner = {row['id']: row['fdc_id'] for row in csv_rows(archive, 'food_nutrient_conversion_factor.csv')}
        for row in csv_rows(archive, 'food_calorie_conversion_factor.csv'):
            fdc_id = owner.get(row['food_nutrient_conversion_factor_id'])
            values = [row['protein_value'], row['fat_value'], row['carbohydrate_value']]
            if fdc_id in foods and all(values):
                foods[fdc_id]['factors'] = tuple(map(float, values))
    return by_description(foods.values())


def read_survey(path):
    with zipfile.ZipFile(path) as archive:
        names = [n for n in archive.namelist() if n.lower().endswith('.json')]
        if len(names) != 1:
            raise Problems(f'FNDDS: {len(names)} fișiere .json în arhivă, se aștepta unul')
        data = json.loads(archive.read(names[0]).decode('utf-8-sig'))
    foods = []
    for row in data['SurveyFoods']:
        food = {'description': row['description'], 'per100g': {}, 'portions': []}
        for n in row.get('foodNutrients', []):
            name = NUTRIENTS.get(n.get('nutrient', {}).get('id'))
            if name and n.get('amount') is not None:
                food['per100g'][name] = float(n['amount'])
        for p in row.get('foodPortions', []):
            if p.get('gramWeight'):
                amount = float(p.get('amount') or 1)
                food['portions'].append((p.get('portionDescription') or p.get('modifier') or '', p['gramWeight'] / amount))
        foods.append(food)
    return by_description(foods)


def by_description(foods):
    result = {}
    for food in foods:
        # Aceeași descriere de două ori: nu știm care e cea bună, deci nu se poate alege.
        key = normal(food['description'])
        result[key] = None if key in result else food
    return result


# Lista aleasă ---------------------------------------------------------------------------------------


def parse_list(text):
    """Rândurile din foods.txt, ca dicționare."""
    entries, problems = [], []
    for number, line in enumerate(text.splitlines(), 1):
        if not line.strip() or line.startswith('#'):
            continue
        parts = [p.strip() for p in line.split('|')]
        if len(parts) != 7:
            problems.append(f'rândul {number}: {len(parts)} coloane, se așteptau 7')
            continue
        food_id, source, usda, ro, en, units, flags = parts
        try:
            entries.append(
                {
                    'id': food_id,
                    'line': number,
                    'source': source,
                    'usda': usda,
                    'name': (split_detail(ro)[0], split_detail(en)[0]),
                    'detail': (split_detail(ro)[1], split_detail(en)[1]),
                    'portions': [parse_unit(u) for u in units.split(';') if u.strip()],
                    **parse_flags(flags),
                }
            )
        except ValueError as error:
            problems.append(f'rândul {number} ({food_id}): {error}')
    if problems:
        raise Problems('\n'.join(problems))
    return entries


def split_detail(text):
    name, _, detail = text.partition(';')
    return name.strip(), detail.strip()


def parse_unit(text):
    """`piece=~120 (fără coajă / without the peel)`."""
    match = re.fullmatch(r'\s*(\w+)=(~?)(\d+(?:\.\d+)?)(?:\s*\(([^/()]+)/([^/()]+)\))?\s*', text)
    if not match:
        raise ValueError(f'unitate scrisă greșit: „{text.strip()}”')
    unit, estimate, grams, ro, en = match.groups()
    note = (ro.strip(), en.strip()) if ro else None
    return {'unit': unit, 'estimate': bool(estimate), 'grams': float(grams), 'note': note}


def parse_flags(text):
    flags = {'common': False, 'aliases': [], 'listedPer': None}
    for flag in filter(None, (f.strip() for f in text.split(';'))):
        if flag == 'common':
            flags['common'] = True
        elif flag.startswith('per='):
            flags['listedPer'] = flag[4:]
        elif flag.startswith('alias='):
            flags['aliases'] = [a.strip() for a in flag[6:].split(',') if a.strip()]
        else:
            raise ValueError(f'semn necunoscut: „{flag}”')
    return flags


# Verificările ---------------------------------------------------------------------------------------


def energy_range(n):
    """Între ce valori pot fi caloriile: 4P + 4C + 9G (+ 7 × alcool), cu fibrele socotite între 0 și 4.

    USDA folosește factori proprii fiecărui aliment (la legume și la integrale, sub 4), deci pe lângă
    interval rămâne o toleranță de 12%, dar cel puțin 12 kcal.
    """
    base = 4 * n['protein'] + 9 * n['fat'] + 7 * n.get('alcohol', 0)
    low = base + 4 * max(0.0, n['carbs'] - n.get('fibre', 0))
    high = base + 4 * n['carbs']
    return low - max(12, 0.12 * low), high + max(12, 0.12 * high)


def matches_usda_factors(food):
    """Caloriile, recalculate cu factorii pe care USDA îi dă chiar pentru alimentul acesta.

    La cacao, de exemplu, carbohidrații (mai mult fibre) au 1,33 kcal/g, deci intervalul obișnuit nu e bun.
    """
    if 'factors' not in food:
        return False
    n = food['per100g']
    expected = sum(factor * n[k] for factor, k in zip(food['factors'], ('protein', 'fat', 'carbs')))
    return abs(expected - n['kcal']) <= max(3, 0.02 * expected)


def check_food(entry, food):
    """Problemele unui aliment (listă goală = bun)."""
    problems = []
    n = food['per100g']
    missing = [k for k in REQUIRED if k not in n]
    if missing:
        return [f'lipsesc din USDA: {", ".join(missing)}']
    if any(v < 0 for v in n.values()):
        problems.append('valori negative')
    total = n['protein'] + n['fat'] + n['carbs'] + n.get('alcohol', 0)
    if total > 101:
        problems.append(f'macronutrienții dau {total:.1f} g la 100 g')
    low, high = energy_range(n)
    if not low <= n['kcal'] <= high and not matches_usda_factors(food):
        problems.append(f'{n["kcal"]:.0f} kcal, în afara {low:.0f}–{high:.0f} (4P + 4C + 9G)')
    if not re.fullmatch(r'[a-z0-9]+(-[a-z0-9]+)*', entry['id']) or len(entry['id']) > 64:
        problems.append('id-ul: doar litere mici, cifre și cratime')
    for text in (*entry['name'], *entry['detail'], *entry['aliases']):
        if re.search('[şţŞŢ]', text):
            problems.append(f'„{text}”: ş/ţ cu sedilă în loc de ș/ț cu virgulă')
    if not all(entry['name']):
        problems.append('lipsește numele în una dintre limbi')
    if bool(entry['detail'][0]) != bool(entry['detail'][1]):
        problems.append('detaliul e doar într-o limbă')
    units = [p['unit'] for p in entry['portions']]
    if len(set(units)) != len(units):
        problems.append('aceeași unitate de două ori')
    for p in entry['portions']:
        if p['unit'] not in UNITS:
            problems.append(f'unitate necunoscută: {p["unit"]}')
        if not 0 < p['grams'] <= MAX_GRAMS:
            problems.append(f'{p["unit"]}: {p["grams"]:g} g')
        # Gramele unei unități vin din USDA; cele estimate de noi se marchează cu „~”.
        known = any(abs(grams - p['grams']) <= max(1, 0.03 * grams) for _, grams in food['portions'])
        if known == p['estimate']:
            listed = '; '.join(f'{text} = {grams:g} g' for text, grams in food['portions']) or 'nicio porție'
            reason = 'e în USDA, scoate „~”' if known else 'nu e în USDA (pune „~” dacă e estimarea noastră)'
            problems.append(f'{p["unit"]}={p["grams"]:g}: {reason}. USDA: {listed}')
    if entry['listedPer'] is not None and entry['listedPer'] not in units:
        problems.append(f'per={entry["listedPer"]}: unitatea lipsește')
    return problems


def build(entries, sources, min_foods=MIN_FOODS, common=COMMON):
    """Lista pentru foods.json; `Problems` cu toate problemele dacă e vreuna."""
    problems, foods = [], []
    seen = {}
    for entry in entries:
        where = f'rândul {entry["line"]} ({entry["id"]})'
        names = [('id', entry['id'])]
        names += [(lang, (entry['name'][i].lower(), entry['detail'][i].lower())) for i, lang in enumerate(('ro', 'en'))]
        for key in names:
            if key in seen:
                problems.append(f'{where}: același {key[0]} ca {seen[key]}')
            seen.setdefault(key, where)
        if entry['source'] not in sources:
            problems.append(f'{where}: sursă necunoscută „{entry["source"]}”')
            continue
        source = sources[entry['source']]
        key = normal(entry['usda'])
        food = source.get(key)
        if food is None:
            if key in source:
                problems.append(f'{where}: „{entry["usda"]}” apare de mai multe ori în USDA')
                continue
            close = difflib.get_close_matches(key, source, n=3, cutoff=0.6)
            problems.append(f'{where}: „{entry["usda"]}” nu e în USDA. Apropiate: {close or "niciuna"}')
            continue
        found = check_food(entry, food)
        problems += [f'{where}: {p}' for p in found]
        if not found:
            foods.append(to_json(entry, food))
    count = sum(1 for e in entries if e['common'])
    if count not in common:
        problems.append(f'{count} alimente obișnuite; se așteptau între {common.start} și {common.stop - 1}')
    if len(entries) < min_foods:
        problems.append(f'{len(entries)} alimente; se așteptau cel puțin {min_foods}')
    if problems:
        raise Problems('\n'.join(problems))
    return foods


def to_json(entry, food):
    def number(value, digits=1):
        value = round(value, digits)
        return int(value) if value == int(value) else value

    n = food['per100g']
    result = {'id': entry['id'], 'name': list(entry['name'])}
    if entry['detail'][0]:
        result['detail'] = list(entry['detail'])
    if entry['aliases']:
        result['aliases'] = entry['aliases']
    result['kcal'] = number(n['kcal'], 0)
    for key in ('protein', 'fat', 'carbs'):
        result[key] = number(n[key])
    if entry['portions']:
        result['portions'] = [
            {'unit': p['unit'], 'grams': number(p['grams']), **({'note': list(p['note'])} if p['note'] else {})}
            for p in sorted(entry['portions'], key=lambda p: UNITS.index(p['unit']))
        ]
    if entry['common']:
        result['common'] = True
    if entry['listedPer']:
        result['listedPer'] = entry['listedPer']
    return result


def render(foods):
    """Un aliment pe rând: diferențele se citesc ușor în git."""
    lines = ',\n'.join(json.dumps(f, ensure_ascii=False, separators=(',', ':')) for f in foods)
    return '{"version":1,"foods":[\n' + lines + '\n]}\n'


def search(sources, text):
    words = text.lower().split()
    for name, source in sources.items():
        for key, food in sorted(source.items()):
            if food and all(w in key for w in words):
                n = food['per100g']
                values = ' / '.join(f'{n.get(k, float("nan")):g}' for k in REQUIRED)
                portions = '; '.join(f'{t} {g:g} g' for t, g in food['portions'])
                print(f'{name} | {food["description"]} | {values} | {portions}')


def main(args):
    for stream in (sys.stdout, sys.stderr):
        stream.reconfigure(encoding='utf-8')
    if not (len(args) == 3 or (len(args) == 4 and args[2] == '--search')):
        print(__doc__)
        return 2
    try:
        sources = {'sr': read_sr_legacy(args[0]), 'fndds': read_survey(args[1])}
        if args[2] == '--search':
            search(sources, args[3])
            return 0
        listing = pathlib.Path(__file__).with_name('foods.txt').read_text(encoding='utf-8')
        foods = build(parse_list(listing), sources)
    except Problems as error:
        print(error, file=sys.stderr)
        print(f'\n{len(str(error).splitlines())} probleme; fișierul nu s-a scris.', file=sys.stderr)
        return 1
    output = pathlib.Path(args[2])
    output.write_text(render(foods), encoding='utf-8', newline='\n')
    print(f'{len(foods)} alimente în {output} ({output.stat().st_size // 1024} KB)')
    return 0


if __name__ == '__main__':
    sys.exit(main(sys.argv[1:]))
