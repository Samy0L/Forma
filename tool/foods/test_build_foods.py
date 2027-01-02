"""Testele lui build_foods.py, cu arhive mici făcute aici: python tool/foods/test_build_foods.py"""

import csv
import io
import json
import pathlib
import sys
import tempfile
import unittest
import zipfile

sys.path.insert(0, str(pathlib.Path(__file__).parent))
import build_foods as b  # noqa: E402


def food(kcal=155.0, protein=12.6, fat=10.6, carbs=1.1, portions=(('large', 50.0),), **extra):
    return {
        'description': 'Egg, whole, cooked, hard-boiled',
        'per100g': {'kcal': kcal, 'protein': protein, 'fat': fat, 'carbs': carbs, **extra},
        'portions': list(portions),
    }


LINE = 'egg-boiled | sr | Egg, whole, cooked, hard-boiled | Ou; fiert | Egg; boiled | piece=50 (fără coajă / without the shell) | common; alias=ouă,eggs'


def entry(line=LINE):
    return b.parse_list(line)[0]


def problems(line=LINE, **values):
    return ' '.join(b.check_food(entry(line), food(**values)))


class ListFormat(unittest.TestCase):
    def test_row(self):
        e = entry()
        self.assertEqual(e['name'], ('Ou', 'Egg'))
        self.assertEqual(e['detail'], ('fiert', 'boiled'))
        self.assertEqual(e['portions'][0]['grams'], 50)
        self.assertEqual(e['portions'][0]['note'], ('fără coajă', 'without the shell'))
        self.assertEqual(e['aliases'], ['ouă', 'eggs'])
        self.assertTrue(e['common'])

    def test_comments_and_bad_rows(self):
        self.assertEqual(b.parse_list('# comentariu\n\n'), [])
        for bad in ('a | sr | X', LINE.replace('piece=50', 'piece:50'), LINE.replace('common', 'comun')):
            with self.assertRaises(b.Problems):
                b.parse_list(bad)


class Checks(unittest.TestCase):
    def test_good(self):
        self.assertEqual(problems(), '')

    def test_energy(self):
        self.assertIn('4P + 4C + 9G', problems(kcal=255))
        self.assertIn('4P + 4C + 9G', problems(kcal=100))
        # Fibrele: 4 kcal/g sau 0, ambele sunt bune; fără ele, aceleași calorii ar fi prea puține.
        bran = dict(protein=15.5, fat=4.3, carbs=64.5)
        self.assertEqual(problems(kcal=216, fibre=42.8, **bran), '')
        self.assertIn('kcal', problems(kcal=216, **bran))
        # Alcoolul are 7 kcal/g.
        self.assertEqual(problems(kcal=83, protein=0.1, fat=0, carbs=2.6, alcohol=10.4), '')

    def test_energy_with_usda_factors(self):
        # Pudra de cacao: în afara intervalului obișnuit, dar exact după factorii dați de USDA pentru ea.
        cocoa = food(kcal=228, protein=19.6, fat=13.7, carbs=57.9, fibre=37)
        self.assertIn('kcal', ' '.join(b.check_food(entry(), cocoa)))
        cocoa['factors'] = (1.83, 8.37, 1.33)
        self.assertEqual(b.check_food(entry(), cocoa), [])
        cocoa['per100g']['kcal'] = 180
        self.assertIn('kcal', ' '.join(b.check_food(entry(), cocoa)))

    def test_missing_and_impossible(self):
        broken = food()
        del broken['per100g']['fat']
        self.assertIn('fat', b.check_food(entry(), broken)[0])
        self.assertIn('la 100 g', problems(kcal=450, protein=50, fat=10, carbs=45))
        self.assertIn('negative', problems(carbs=-1))

    def test_portions(self):
        self.assertIn('nu e în USDA', problems(LINE.replace('piece=50', 'piece=60')))
        self.assertEqual(problems(LINE.replace('piece=50', 'piece=~60')), '')
        self.assertIn('scoate', problems(LINE.replace('piece=50', 'piece=~50')))
        self.assertIn('necunoscută', problems(LINE.replace('piece=50', 'bowl=50')))
        self.assertIn('de două ori', problems(LINE.replace('piece=50', 'piece=50; piece=50')))
        self.assertIn('per=tablespoon', problems(LINE + '; per=tablespoon'))

    def test_texts(self):
        self.assertIn('sedilă', problems(LINE.replace('fiert', 'prăjit în tigaie şi')))
        self.assertIn('într-o limbă', problems(LINE.replace('Egg; boiled', 'Egg')))
        self.assertIn('id-ul', problems(LINE.replace('egg-boiled', 'Egg_Boiled')))


class Build(unittest.TestCase):
    def setUp(self):
        self.sources = {'sr': b.by_description([food()]), 'fndds': {}}

    def build(self, text):
        return b.build(b.parse_list(text), self.sources, min_foods=1, common=range(0, 5))

    def test_output(self):
        foods = self.build(LINE)
        self.assertEqual(
            foods,
            [
                {
                    'id': 'egg-boiled',
                    'name': ['Ou', 'Egg'],
                    'detail': ['fiert', 'boiled'],
                    'aliases': ['ouă', 'eggs'],
                    'kcal': 155,
                    'protein': 12.6,
                    'fat': 10.6,
                    'carbs': 1.1,
                    'portions': [{'unit': 'piece', 'grams': 50, 'note': ['fără coajă', 'without the shell']}],
                    'common': True,
                }
            ],
        )
        text = b.render(foods)
        self.assertEqual(json.loads(text), {'version': 1, 'foods': foods})
        self.assertEqual(text, b.render(self.build(LINE)), 'același fișier la fiecare rulare')

    def test_all_problems_at_once(self):
        with self.assertRaises(b.Problems) as caught:
            self.build('\n'.join([LINE, LINE, LINE.replace('egg-boiled', 'egg').replace('hard-boiled', 'hard boild')]))
        text = str(caught.exception)
        self.assertIn('același id', text)
        self.assertIn('același ro', text)
        self.assertIn('Apropiate: [\'egg, whole, cooked, hard-boiled\']', text)

    def test_too_few(self):
        with self.assertRaises(b.Problems) as caught:
            b.build(b.parse_list(LINE), self.sources)
        self.assertIn('cel puțin 200', str(caught.exception))

    def test_duplicate_description_in_usda(self):
        self.sources['sr'] = b.by_description([food(), food()])
        with self.assertRaises(b.Problems):
            self.build(LINE)


class Archives(unittest.TestCase):
    def setUp(self):
        folder = tempfile.TemporaryDirectory()
        self.addCleanup(folder.cleanup)
        self.folder = pathlib.Path(folder.name)

    def archive(self, name, files):
        path = self.folder / name
        with zipfile.ZipFile(path, 'w') as z:
            for member, content in files.items():
                z.writestr(member, content)
        return path

    def test_sr_legacy(self):
        def table(*rows):
            out = io.StringIO()
            csv.writer(out, quoting=csv.QUOTE_ALL).writerows(rows)
            return out.getvalue()

        path = self.archive(
            'sr.zip',
            {
                'FoodData/food.csv': table(
                    ('fdc_id', 'data_type', 'description', 'food_category_id', 'publication_date'),
                    ('1', 'sr_legacy_food', "Apples, raw, with skin (Includes foods for USDA's Food Distribution Program)", '9', ''),
                    ('2', 'foundation_food', 'Altceva', '9', ''),
                ),
                'FoodData/food_nutrient.csv': table(
                    ('id', 'fdc_id', 'nutrient_id', 'amount'),
                    ('1', '1', '1008', '52'), ('2', '1', '1003', '0.26'), ('3', '1', '1004', '0.17'),
                    ('4', '1', '1005', '13.81'), ('5', '1', '1079', '2.4'), ('6', '1', '1087', '6'), ('7', '2', '1008', '9'),
                ),
                'FoodData/food_portion.csv': table(
                    ('id', 'fdc_id', 'seq_num', 'amount', 'measure_unit_id', 'portion_description', 'modifier', 'gram_weight'),
                    ('1', '1', '1', '2', '9999', '', 'medium', '364'),
                ),
                'FoodData/food_nutrient_conversion_factor.csv': table(('id', 'fdc_id'), ('7', '1'), ('8', '1'), ('9', '2')),
                'FoodData/food_calorie_conversion_factor.csv': table(
                    ('food_nutrient_conversion_factor_id', 'protein_value', 'fat_value', 'carbohydrate_value'),
                    ('7', '3.36', '8.37', '3.6'), ('9', '4', '9', '4'),
                ),
            },
        )
        foods = b.read_sr_legacy(path)
        self.assertEqual(list(foods), ['apples, raw, with skin'])
        apple = foods['apples, raw, with skin']
        self.assertEqual(apple['per100g'], {'kcal': 52, 'protein': 0.26, 'fat': 0.17, 'carbs': 13.81, 'fibre': 2.4})
        self.assertEqual(apple['portions'], [('medium', 182)])
        self.assertEqual(apple['factors'], (3.36, 8.37, 3.6))

    def test_survey(self):
        data = {
            'SurveyFoods': [
                {
                    'description': 'Cornmeal mush',
                    'foodNutrients': [{'nutrient': {'id': 1008, 'number': '208'}, 'amount': 62}],
                    'foodPortions': [{'portionDescription': '1 cup', 'gramWeight': 240}],
                }
            ]
        }
        foods = b.read_survey(self.archive('survey.zip', {'survey.json': json.dumps(data)}))
        self.assertEqual(foods['cornmeal mush']['per100g'], {'kcal': 62})
        self.assertEqual(foods['cornmeal mush']['portions'], [('1 cup', 240)])

    def test_missing_file(self):
        with self.assertRaises(b.Problems):
            b.read_sr_legacy(self.archive('gol.zip', {'citeste.txt': ''}))


class TheList(unittest.TestCase):
    """foods.txt, fără fișierele USDA: formatul, numele și id-urile."""

    def test_list(self):
        text = pathlib.Path(__file__).with_name('foods.txt').read_text(encoding='utf-8')
        entries = b.parse_list(text)
        self.assertGreaterEqual(len(entries), b.MIN_FOODS)
        self.assertIn(sum(1 for e in entries if e['common']), b.COMMON)
        for key in ('id', 'usda'):
            values = [e[key] for e in entries]
            self.assertEqual(sorted({v for v in values if values.count(v) > 1}), [], key)
        for i in (0, 1):
            names = [(e['name'][i].lower(), e['detail'][i].lower()) for e in entries]
            self.assertEqual(sorted({n for n in names if names.count(n) > 1}), [])
        # Valorile sunt cele reale doar cu arhivele; aici se verifică tot ce nu ține de ele.
        for e in entries:
            portions = [('', p['grams']) for p in e['portions'] if not p['estimate']]
            with self.subTest(e['id']):
                self.assertIn(e['source'], ('sr', 'fndds'))
                self.assertEqual(b.check_food(e, food(portions=portions)), [])


if __name__ == '__main__':
    unittest.main()
