"""Testele măsurătorii, cu un client fals: niciun apel spre Google, nicio cheie.

    python -m unittest discover -s tool/vision_eval/tests
"""

from __future__ import annotations

import hashlib
import io
import json
import re
import shutil
import sys
import tempfile
import unittest
from collections import Counter
from contextlib import redirect_stderr, redirect_stdout
from datetime import date
from pathlib import Path
from unittest import mock

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))

import answer  # noqa: E402
import catalog  # noqa: E402
import clients  # noqa: E402
import dataset  # noqa: E402
import evaluation  # noqa: E402
import images  # noqa: E402
import pricing  # noqa: E402
import report  # noqa: E402
import run_eval  # noqa: E402
import spec  # noqa: E402

REPO = Path(__file__).resolve().parents[3]


def reply_json(status, kind=None, alternatives=(), confidence=0.9) -> str:
    return json.dumps({'status': status, 'type': kind, 'alternatives': list(alternatives), 'confidence': confidence})


class FakeClient:
    """Întoarce răspunsuri pregătite, după textul de lângă poză și ordinea apelurilor."""

    def __init__(self, model, replies):
        self.model = model
        self._replies = list(replies)
        self.calls: list[tuple[bytes, str]] = []

    def classify(self, image_jpeg, user_text):
        self.calls.append((image_jpeg, user_text))
        item = self._replies.pop(0)
        if isinstance(item, BaseException):
            raise item
        return item


class FakeClock:
    def __init__(self, steps):
        self._times = []
        t = 0.0
        for step in steps:
            self._times += [t, t + step]
            t += step + 1
        self._i = -1

    def __call__(self):
        self._i += 1
        return self._times[self._i]


def make_photo(path: Path, size=(3000, 2000), orientation: int | None = None) -> None:
    from PIL import Image

    image = Image.new('RGB', size, (120, 90, 60))
    exif = Image.Exif()
    exif[0x010F] = 'TelefonTest'  # Make
    exif[0x9003] = '2026:12:23 10:00:00'  # DateTimeOriginal
    if orientation:
        exif[0x0112] = orientation
    image.save(path, format='JPEG', exif=exif.tobytes())


class TempFolder(unittest.TestCase):
    def setUp(self):
        self.dir = Path(tempfile.mkdtemp(prefix='forma-vision-'))

    def tearDown(self):
        shutil.rmtree(self.dir, ignore_errors=True)

    def write_csv(self, text: str) -> None:
        (self.dir / dataset.LABELS_FILE).write_text(text, encoding='utf-8')


class CatalogTest(unittest.TestCase):
    def test_tipurile_sunt_exact_cele_din_aplicatie(self):
        source = (REPO / 'lib/features/onboarding/domain/equipment.dart').read_text(encoding='utf-8')
        body = re.search(r'enum EquipmentType \{(.*?)\n\}', source, re.S).group(1)
        body = re.sub(r'///.*', '', body)
        dart = [name.strip() for name in body.split(',') if name.strip()]
        self.assertEqual(list(catalog.TYPES), dart)
        self.assertEqual(len(catalog.TYPES), 24)

    def test_schema_foloseste_aceleasi_tipuri(self):
        props = answer.SCHEMA['properties']
        self.assertEqual(props['type']['anyOf'][0]['enum'], list(catalog.TYPES))
        self.assertEqual(props['alternatives']['items']['enum'], list(catalog.TYPES))
        self.assertFalse(answer.SCHEMA['additionalProperties'])

    def test_promptul_numeste_toate_tipurile(self):
        for kind in catalog.TYPES:
            self.assertIn(f'- {kind}: ', answer.SYSTEM_PROMPT)
        self.assertIn('gym', answer.user_prompt('sala'))
        self.assertIn('home', answer.user_prompt('acasa'))
        self.assertEqual(answer.user_prompt(None), 'Which equipment is it?')


class AnswerTest(unittest.TestCase):
    def test_sigur(self):
        a = answer.parse_answer(reply_json('confident', 'romanChair', confidence=0.93))
        self.assertEqual((a.status, a.type, a.alternatives, a.confidence), ('confident', 'romanChair', (), 0.93))

    def test_nesigur_ia_prima_varianta_cand_lipseste_tipul(self):
        a = answer.parse_answer(reply_json('unsure', None, ['barbell', 'ezBar'], 0.4))
        self.assertEqual((a.type, a.alternatives), ('barbell', ('barbell', 'ezBar')))

    def test_nimic(self):
        a = answer.parse_answer(reply_json('none', None, [], 0.8))
        self.assertEqual((a.status, a.type), ('none', None))

    def test_json_intre_ghilimele_de_cod(self):
        text = '```json\n' + reply_json('confident', 'abWheel') + '\n```'
        self.assertEqual(answer.parse_answer(text).type, 'abWheel')

    def test_raspunsuri_invalide(self):
        cases = {
            'gol': '',
            'nu e JSON': 'banca romana',
            'listă': '[]',
            'câmp în plus': json.dumps({'status': 'none', 'type': None, 'alternatives': [], 'confidence': 1, 'x': 1}),
            'tip necunoscut': reply_json('confident', 'rowingMachine'),
            'sigur fără tip': reply_json('confident', None),
            'sigur cu variante': reply_json('confident', 'barbell', ['barbell', 'ezBar']),
            'nesigur cu o variantă': reply_json('unsure', 'barbell', ['barbell'], 0.3),
            'nesigur cu patru': reply_json('unsure', 'barbell', ['barbell', 'ezBar', 'dumbbells', 'flatBench'], 0.3),
            'nesigur, tip în afara variantelor': reply_json('unsure', 'abWheel', ['barbell', 'ezBar'], 0.3),
            'variante repetate': reply_json('unsure', 'barbell', ['barbell', 'barbell'], 0.3),
            'nimic cu tip': reply_json('none', 'barbell'),
            'încredere peste 1': reply_json('confident', 'barbell', confidence=1.5),
            'încredere booleană': reply_json('confident', 'barbell', confidence=True),
            'status necunoscut': reply_json('maybe', 'barbell'),
        }
        for name, text in cases.items():
            with self.subTest(name), self.assertRaises(answer.InvalidAnswer):
                answer.parse_answer(text)


class SharedCasesTest(unittest.TestCase):
    """Aceleași cazuri le trece și funcția `recognize-equipment` (TypeScript)."""

    def setUp(self):
        self.cases = json.loads(spec.CASES_FILE.read_text(encoding='utf-8'))

    def test_cazurile_valide(self):
        for case in self.cases['valid']:
            with self.subTest(case['name']):
                a = answer.parse_answer(case['text'])
                want = case['answer']
                self.assertEqual(
                    (a.status, a.type, list(a.alternatives), a.confidence),
                    (want['status'], want['type'], want['alternatives'], want['confidence']),
                )

    def test_cazurile_invalide(self):
        for case in self.cases['invalid']:
            with self.subTest(case['name']), self.assertRaises(answer.InvalidAnswer):
                answer.parse_answer(case['text'])

    def test_fisierul_comun_e_sursa_textelor(self):
        self.assertEqual(spec.SPEC['version'], 1)
        self.assertEqual([t['id'] for t in spec.SPEC['types']], list(catalog.TYPES))
        self.assertEqual(answer.MAX_ALTERNATIVES, spec.SPEC['max_alternatives'])
        self.assertTrue(answer.SYSTEM_PROMPT.startswith(spec.SPEC['system_prompt'][0]))
        self.assertNotIn('{types}', answer.SYSTEM_PROMPT)
        self.assertEqual(answer.user_prompt('acasa'), spec.SPEC['user_prompt']['acasa'])

    def test_promptul_compus_e_acelasi_ca_in_functie(self):
        digest = hashlib.sha256(answer.SYSTEM_PROMPT.encode('utf-8')).hexdigest()
        self.assertEqual(digest, self.cases['system_prompt_sha256'])


class DatasetTest(TempFolder):
    def test_setul_bun(self):
        make_photo(self.dir / 'a.jpg')
        (self.dir / 'sub').mkdir()
        make_photo(self.dir / 'sub' / 'b.jpg')
        make_photo(self.dir / 'c.jpg')
        self.write_csv('fișier,tip,profil\na.jpg,romanChair,acasa\nsub/b.jpg,nimic,\nc.jpg,latPulldownMachine,SALA\n\n')
        samples = dataset.load_dataset(self.dir)
        self.assertEqual([(s.file, s.label, s.profile) for s in samples],
                         [('a.jpg', 'romanChair', 'acasa'), ('sub/b.jpg', 'nimic', None),
                          ('c.jpg', 'latPulldownMachine', 'sala')])

    def test_toate_problemele_odata(self):
        make_photo(self.dir / 'a.jpg')
        (self.dir / 'x.heic').write_bytes(b'0')
        self.write_csv('fisier,tip,profil\n'
                       'a.jpg,banca,acasa\n'
                       'a.jpg,romanChair,\n'
                       'lipsa.jpg,abWheel,\n'
                       'x.heic,abWheel,\n'
                       '../afara.jpg,abWheel,\n'
                       ',abWheel,\n')
        with self.assertRaises(dataset.DatasetError) as e:
            dataset.load_dataset(self.dir)
        message = str(e.exception)
        for part in ('tip necunoscut „banca”', 'apare de două ori', '„lipsa.jpg” nu există', 'HEIC',
                     'iese din folder', 'lipsește fișierul'):
            self.assertIn(part, message)

    def test_profil_necunoscut(self):
        make_photo(self.dir / 'a.jpg')
        self.write_csv('fisier,tip,profil\na.jpg,abWheel,birou\n')
        with self.assertRaisesRegex(dataset.DatasetError, 'profil necunoscut'):
            dataset.load_dataset(self.dir)

    def test_antet_gresit_si_fara_csv(self):
        with self.assertRaisesRegex(dataset.DatasetError, 'Lipsește etichete.csv'):
            dataset.load_dataset(self.dir)
        self.write_csv('poza,eticheta\na.jpg,abWheel\n')
        with self.assertRaisesRegex(dataset.DatasetError, 'antetul'):
            dataset.load_dataset(self.dir)

    def test_folderul_din_repo_e_refuzat(self):
        with self.assertRaisesRegex(dataset.DatasetError, 'e în repo'):
            dataset.load_dataset(REPO / 'tool')
        with self.assertRaisesRegex(dataset.DatasetError, 'e în repo'):
            dataset.ensure_outside_repo(REPO / 'tool' / 'vision_eval' / 'rezultate', 'Dosarul')
        dataset.ensure_outside_repo(self.dir, 'Dosarul')


class FolderLabelsTest(TempFolder):
    def put(self, *parts: str) -> Path:
        path = self.dir.joinpath(*parts)
        path.parent.mkdir(parents=True, exist_ok=True)
        make_photo(path, size=(40, 30))
        return path

    def test_structura_buna_scrie_etichetele(self):
        self.put('acasa', 'romanChair', 'IMG_1.jpg')
        self.put('acasa', 'nimic', 'camera.png')
        self.put('Sala', 'latPulldownMachine', 'sala 04.JPG')
        (self.dir / 'Sala' / '.DS_Store').write_bytes(b'0')
        (self.dir / 'acasa' / 'romanChair' / 'Thumbs.db').write_bytes(b'0')
        generated = dataset.labels_from_folders(self.dir)
        self.assertEqual((generated.rows, generated.written, generated.previous), (3, True, None))
        csv_text = (self.dir / dataset.LABELS_FILE).read_bytes().decode('utf-8')
        self.assertEqual(csv_text, 'fisier,tip,profil\n'
                                   'acasa/nimic/camera.png,nimic,acasa\n'
                                   'acasa/romanChair/IMG_1.jpg,romanChair,acasa\n'
                                   'Sala/latPulldownMachine/sala 04.JPG,latPulldownMachine,sala\n')
        samples = dataset.load_dataset(self.dir)
        self.assertEqual([(s.label, s.profile) for s in samples],
                         [('nimic', 'acasa'), ('romanChair', 'acasa'), ('latPulldownMachine', 'sala')])

    def test_a_doua_oara_nu_rescrie(self):
        self.put('sala', 'abWheel', 'a.jpg')
        dataset.labels_from_folders(self.dir)
        again = dataset.labels_from_folders(self.dir)
        self.assertEqual((again.written, again.previous), (False, None))

    def test_csv_diferit_e_pastrat_in_vechi(self):
        self.put('sala', 'abWheel', 'a.jpg')
        self.write_csv('fisier,tip,profil\nx.jpg,barbell,\n')
        generated = dataset.labels_from_folders(self.dir)
        self.assertEqual(generated.previous, self.dir / dataset.PREVIOUS_LABELS_FILE)
        self.assertIn('x.jpg,barbell', generated.previous.read_text(encoding='utf-8'))
        self.assertIn('sala/abWheel/a.jpg,abWheel,sala', (self.dir / dataset.LABELS_FILE).read_text(encoding='utf-8'))

    def test_fara_foldere_de_profil_ramane_csv_ul_scris_de_mana(self):
        make_photo(self.dir / 'a.jpg')
        self.write_csv('fisier,tip,profil\na.jpg,romanChair,acasa\n')
        self.assertIsNone(dataset.labels_from_folders(self.dir))
        self.assertEqual(dataset.load_dataset(self.dir)[0].label, 'romanChair')

    def test_nume_necunoscute_opresc_cu_toate_problemele(self):
        self.put('acasa', 'romanChair', 'a.jpg')
        self.put('birou', 'abWheel', 'b.jpg')
        self.put('sala', 'banca_romana', 'c.jpg')
        self.put('sala', 'abWheel', 'mai_adanc', 'd.jpg')
        self.put('e.jpg')
        self.put('acasa', 'f.jpg')
        (self.dir / 'sala' / 'abWheel' / 'g.heic').write_bytes(b'0')
        with self.assertRaises(dataset.DatasetError) as e:
            dataset.labels_from_folders(self.dir)
        message = str(e.exception)
        for part in ('folder necunoscut „birou”', 'folder necunoscut „sala/banca_romana”',
                     'folder neașteptat „sala/abWheel/mai_adanc”', '„e.jpg” stă direct în folder',
                     '„acasa/f.jpg” stă direct în folderul profilului', '„sala/abWheel/g.heic” nu e JPEG',
                     'Tipurile valide: nimic, chestPressMachine,', 'sitUpBench.'):
            self.assertIn(part, message)
        self.assertFalse((self.dir / dataset.LABELS_FILE).exists())

    def test_foldere_fara_poze(self):
        (self.dir / 'acasa' / 'abWheel').mkdir(parents=True)
        with self.assertRaisesRegex(dataset.DatasetError, 'nicio poză'):
            dataset.labels_from_folders(self.dir)

    def test_folderul_din_repo_e_refuzat(self):
        with self.assertRaisesRegex(dataset.DatasetError, 'e în repo'):
            dataset.labels_from_folders(REPO / 'tool')


class ImagesTest(TempFolder):
    def test_micsorata_fara_exif_cu_orientarea_aplicata(self):
        from PIL import Image

        path = self.dir / 'p.jpg'
        make_photo(path, size=(3000, 2000), orientation=6)  # 6 = rotită 90°: în picioare după aplicare
        data = images.prepare_image(path)
        with Image.open(io.BytesIO(data)) as out:
            self.assertEqual(out.format, 'JPEG')
            self.assertEqual(out.size, (683, 1024))
            self.assertEqual(len(out.getexif()), 0)
        self.assertNotIn(b'TelefonTest', data)

    def test_poza_mica_ramane_la_fel(self):
        from PIL import Image

        path = self.dir / 'mica.png'
        Image.new('RGB', (640, 480)).save(path)
        with Image.open(io.BytesIO(images.prepare_image(path))) as out:
            self.assertEqual(out.size, (640, 480))


class GuardsTest(unittest.TestCase):
    def test_doar_regiunea_eu(self):
        self.assertEqual(clients.check_region('eu', {}), 'eu')
        for region in ('us', 'global', 'europe-west4', 'EU', ''):
            with self.subTest(region), self.assertRaises(clients.SetupError):
                clients.check_region(region, {})

    def test_regiunea_din_mediu(self):
        clients.check_region('eu', {'CLOUD_ML_REGION': 'eu', 'GOOGLE_CLOUD_LOCATION': ''})
        for name in clients.REGION_ENV:
            with self.subTest(name), self.assertRaisesRegex(clients.SetupError, name):
                clients.check_region('eu', {name: 'us-east5'})

    def test_fara_chei_in_mediu(self):
        clients.check_environment({'PATH': 'x', 'GOOGLE_API_KEY': '  '})
        for name in clients.FORBIDDEN_ENV:
            with self.subTest(name), self.assertRaisesRegex(clients.SetupError, name):
                clients.check_environment({name: 'ceva'})

    def test_proiectul(self):
        self.assertEqual(clients.check_project('forma-vision-eval'), 'forma-vision-eval')
        for bad in (None, '', 'Forma', 'ab', 'proiect_cu_underscore'):
            with self.subTest(bad), self.assertRaises(clients.SetupError):
                clients.check_project(bad)

    def test_build_clients_verifica_inainte_de_credentiale(self):
        with mock.patch.object(clients, 'load_adc') as adc:
            with self.assertRaises(clients.SetupError):
                clients.build_clients(['haiku'], 'forma-vision-eval', 'us', 'low', env={})
            with self.assertRaises(clients.SetupError):
                clients.build_clients(['haiku'], 'forma-vision-eval', 'eu', 'low',
                                      env={'GOOGLE_APPLICATION_CREDENTIALS': 'cheie.json'})
            with self.assertRaises(clients.SetupError):
                clients.build_clients(['haiku'], 'forma-vision-eval', 'eu', 'max', env={})
            adc.assert_not_called()

    def test_contul_de_serviciu_e_refuzat(self):
        service_account = type('Credentials', (), {'__module__': 'google.oauth2.service_account'})()
        fake_auth = mock.MagicMock()
        fake_auth.default.return_value = (service_account, 'p')
        fake_exceptions = mock.MagicMock(DefaultCredentialsError=type('E', (Exception,), {}))
        modules = {'google': mock.MagicMock(auth=fake_auth), 'google.auth': fake_auth,
                   'google.auth.exceptions': fake_exceptions}
        with mock.patch.dict(sys.modules, modules), self.assertRaisesRegex(clients.SetupError, 'cont de serviciu'):
            clients.load_adc()


class PricingTest(unittest.TestCase):
    def test_cost(self):
        self.assertAlmostEqual(pricing.cost_usd('claude-haiku-5-5', 1_000_000, 1_000_000), 0.66)
        self.assertAlmostEqual(pricing.cost_usd('claude-sonnet-5-6', 2_000, 500), (2_000 * 2.2 + 500 * 11) / 1e6)
        self.assertEqual(set(pricing.PRICES), set(clients.MODELS.values()))
        self.assertEqual(clients.MODELS['sonnet'], 'claude-sonnet-5-6')

    def test_gemini_introductiv_apoi_standard(self):
        intro = pricing.prices_for(date(2026, 12, 31))['gemini-3.8-flash']
        standard = pricing.prices_for(date(2027, 1, 1))['gemini-3.8-flash']
        self.assertEqual((intro.input_per_m, intro.output_per_m), (0.825, 4.125))
        self.assertEqual((standard.input_per_m, standard.output_per_m), (1.65, 8.25))
        self.assertIn('introductiv', intro.note)
        for day in (date(2026, 12, 23), date(2027, 3, 1)):
            prices = pricing.prices_for(day)
            self.assertEqual(set(prices), set(clients.MODELS.values()))
            self.assertTrue(all(p.source.startswith('https://cloud.google.com/') for p in prices.values()))


def sample(file, label, profile=None):
    return dataset.Sample(path=Path(file), file=file, label=label, profile=profile)


def run_fake():
    haiku = FakeClient('claude-haiku-5-5', [
        clients.Reply(reply_json('confident', 'romanChair'), 1500, 200),
        clients.Reply(reply_json('unsure', 'barbell', ['barbell', 'ezBar'], 0.4), 1500, 300),
        clients.Reply(reply_json('confident', 'flatBench'), 1500, 200),
        clients.Reply(reply_json('none', None, [], 0.7), 1500, 100),
        clients.Reply(reply_json('none', None, [], 0.7), 1500, 100),
    ])
    gemini = FakeClient('gemini-3.8-flash', [
        clients.Reply('nu stiu', 1200, 50),
        clients.Reply(None, 1200, 0, refusal='blocat (SAFETY)'),
        RuntimeError('503 indisponibil'),
        clients.Reply(reply_json('unsure', 'dumbbells', ['dumbbells', 'adjustableDumbbells'], 0.3), 1200, 80),
        clients.Reply(reply_json('confident', 'abWheel'), 1200, 80),
    ])
    samples = [
        (sample('a.jpg', 'romanChair', 'acasa'), b'A'),
        (sample('b.jpg', 'ezBar', 'sala'), b'B'),
        (sample('c.jpg', 'adjustableBench', 'acasa'), b'C'),
        (sample('d.jpg', 'nimic'), b'D'),
        (sample('e.jpg', 'wallCable', 'acasa'), b'E'),
    ]
    clock = FakeClock([1.0, 2.0, 1.5, 3.0, 1.2, 0.5, 2.5, 4.0, 1.0, 2.0])
    progress = []
    results, interrupted = evaluation.evaluate(samples, [haiku, gemini], clock=clock,
                                               on_progress=lambda i, s: progress.append((i, s.file)))
    return results, interrupted, haiku, gemini, progress


class EvaluationTest(unittest.TestCase):

    def test_rezultatele_fiecarei_poze(self):
        results, interrupted, haiku, _, progress = run_fake()
        self.assertFalse(interrupted)
        self.assertEqual(progress, [(1, 'a.jpg'), (2, 'b.jpg'), (3, 'c.jpg'), (4, 'd.jpg'), (5, 'e.jpg')])
        self.assertEqual(haiku.calls[0], (b'A', answer.user_prompt('acasa')))
        self.assertEqual(haiku.calls[3], (b'D', answer.user_prompt(None)))
        by = {(r.model, r.file): r for r in results}
        self.assertEqual(by['claude-haiku-5-5', 'a.jpg'].outcome, evaluation.CORRECT)
        self.assertEqual(by['claude-haiku-5-5', 'b.jpg'].outcome, evaluation.UNSURE_HIT)
        self.assertEqual(by['claude-haiku-5-5', 'c.jpg'].outcome, evaluation.WRONG)
        self.assertEqual(by['claude-haiku-5-5', 'd.jpg'].outcome, evaluation.NONE_CORRECT)
        self.assertEqual(by['claude-haiku-5-5', 'e.jpg'].outcome, evaluation.NONE_MISS)
        self.assertEqual(by['gemini-3.8-flash', 'a.jpg'].outcome, evaluation.INVALID)
        self.assertIn('nu e JSON', by['gemini-3.8-flash', 'a.jpg'].detail)
        self.assertEqual(by['gemini-3.8-flash', 'b.jpg'].outcome, evaluation.REFUSAL)
        self.assertEqual(by['gemini-3.8-flash', 'c.jpg'].outcome, evaluation.ERROR)
        self.assertEqual(by['gemini-3.8-flash', 'c.jpg'].detail, 'RuntimeError: 503 indisponibil')
        self.assertEqual(by['gemini-3.8-flash', 'd.jpg'].outcome, evaluation.UNSURE_MISS)
        self.assertEqual(by['gemini-3.8-flash', 'e.jpg'].outcome, evaluation.WRONG)
        self.assertAlmostEqual(by['claude-haiku-5-5', 'a.jpg'].seconds, 1.0)
        gemini = pricing.PRICES['gemini-3.8-flash']  # depinde de zi: introductiv sau standard
        self.assertAlmostEqual(by['gemini-3.8-flash', 'a.jpg'].cost,
                               (1200 * gemini.input_per_m + 50 * gemini.output_per_m) / 1e6)
        self.assertEqual(by['gemini-3.8-flash', 'c.jpg'].cost, 0.0)
        line = by['claude-haiku-5-5', 'b.jpg'].to_json()
        self.assertEqual((line['rezultat'], line['variante'], line['profil']), ('nesigur_cu_varianta_buna', ['barbell', 'ezBar'], 'sala'))

    def test_cifrele_pe_model(self):
        results, *_ = run_fake()
        haiku = evaluation.summarize(results, 'claude-haiku-5-5')
        self.assertEqual(haiku.calls, 5)
        self.assertAlmostEqual(haiku.rate(*evaluation.USEFUL), 3 / 5)
        self.assertEqual(haiku.predicted, {'flatBench': (1, 0), 'romanChair': (1, 1)})
        self.assertEqual(haiku.confusions, Counter({('adjustableBench', 'flatBench'): 1, ('wallCable', 'nimic'): 1}))
        self.assertEqual(haiku.by_label['ezBar'].outcomes[evaluation.UNSURE_HIT], 1)
        # Timpii lui Haiku: 1.0, 1.5, 1.2, 2.5, 1.0.
        self.assertAlmostEqual(haiku.median_seconds, 1.2)
        self.assertAlmostEqual(haiku.p90_seconds, 2.5)
        self.assertAlmostEqual(haiku.mean_cost, sum(r.cost for r in results if r.model == 'claude-haiku-5-5') / 5)

        gemini = evaluation.summarize(results, 'gemini-3.8-flash')
        self.assertEqual(len(gemini.failures), 3)
        self.assertIn(('nimic', 'nesigur: dumbbells / adjustableDumbbells'), gemini.confusions)
        # Eroarea nu intră în timpi: 2.0, 3.0, 4.0, 2.0.
        self.assertAlmostEqual(gemini.median_seconds, 2.5)

    def test_oprirea_cu_ctrl_c_pastreaza_ce_s_a_facut(self):
        client = FakeClient('claude-haiku-5-5', [clients.Reply(reply_json('confident', 'abWheel'), 10, 10),
                                                  KeyboardInterrupt()])
        samples = [(sample('a.jpg', 'abWheel'), b'A'), (sample('b.jpg', 'abWheel'), b'B')]
        results, interrupted = evaluation.evaluate(samples, [client])
        self.assertTrue(interrupted)
        self.assertEqual([r.file for r in results], ['a.jpg'])

    def test_percentila(self):
        self.assertIsNone(evaluation.percentile([], 0.9))
        self.assertEqual(evaluation.percentile(list(range(1, 11)), 0.9), 9)
        self.assertEqual(evaluation.percentile([5.0], 0.9), 5.0)


class ReportTest(unittest.TestCase):
    def test_raportul(self):
        results, *_ = run_fake()
        stats = [evaluation.summarize(results, m) for m in ('claude-haiku-5-5', 'gemini-3.8-flash')]
        with mock.patch.object(report, 'PRICES', pricing.prices_for(date(2026, 12, 23))):
            text = report.render_report(stats, when='23.12.2026 21:00', region='eu', effort='low', photos=5,
                                        profiles=Counter({'acasa': 3, 'sala': 1, None: 1}), interrupted=True)
        for part in ('# Recunoașterea aparatelor', 'multi-regiunea „eu”', 'acasa: 3', 'fără profil: 1',
                     'Rulare oprită', '| claude-haiku-5-5 | 3/5 (60%) | 1/5 (20%) | 1/5 (20%) | 1/1 (100%)',
                     'Bancă romană 45° (`romanChair`)', '### Cu ce confundă',
                     '| Bancă reglabilă (`adjustableBench`) | Bancă plată (`flatBench`) | 1 |',
                     'nesigur: dumbbells / adjustableDumbbells', '`b.jpg`: refuz, blocat (SAFETY)',
                     '`c.jpg`: eroare, RuntimeError: 503 indisponibil', '| claude-haiku-5-5 | $0.11 | $0.55 |',
                     '| gemini-3.8-flash | $0.825 | $4.125 |', 'preț introductiv, până la 31.12.2026'):
            self.assertIn(part, text)


class RunEvalTest(TempFolder):
    def setUp(self):
        super().setUp()
        make_photo(self.dir / 'a.jpg')
        make_photo(self.dir / 'b.jpg')
        self.write_csv('fisier,tip,profil\na.jpg,romanChair,acasa\nb.jpg,nimic,\n')

    def run_main(self, *args):
        out, err = io.StringIO(), io.StringIO()
        with redirect_stdout(out), redirect_stderr(err):
            code = run_eval.main([str(self.dir), *args])
        return code, out.getvalue(), err.getvalue()

    def test_rularea_din_foldere(self):
        shutil.rmtree(self.dir)
        self.dir.mkdir()
        for parts in (('acasa', 'romanChair', 'a.jpg'), ('sala', 'nimic', 'b.jpg')):
            path = self.dir.joinpath(*parts)
            path.parent.mkdir(parents=True)
            make_photo(path, size=(40, 30))
        code, out, _ = self.run_main('--dry-run')
        self.assertEqual(code, 0)
        self.assertIn('Etichetele din foldere: am scris etichete.csv (2 poze).', out)
        self.assertIn('Apeluri: 6.', out)
        (self.dir / 'sala' / 'bicicleta').mkdir()
        code, _, err = self.run_main('--dry-run')
        self.assertEqual(code, 2)
        self.assertIn('folder necunoscut „sala/bicicleta”', err)

    def test_verificarea_fara_apeluri(self):
        with mock.patch.object(run_eval, 'build_clients') as build:
            code, out, _ = self.run_main('--dry-run')
        self.assertEqual(code, 0)
        self.assertIn('Apeluri: 6.', out)
        build.assert_not_called()
        self.assertFalse(list(self.dir.glob('raport-*')))

    def test_alta_regiune_e_refuzata(self):
        code, _, err = self.run_main('--region', 'us', '--dry-run')
        self.assertEqual(code, 2)
        self.assertIn('doar „eu”', err)

    def test_model_necunoscut_si_rezultate_in_repo(self):
        code, _, err = self.run_main('--models', 'haiku,gpt', '--dry-run')
        self.assertEqual(code, 2)
        self.assertIn('gpt', err)
        code, _, err = self.run_main('--out', str(REPO / 'tool' / 'vision_eval'), '--dry-run')
        self.assertEqual(code, 2)
        self.assertIn('e în repo', err)

    def test_rularea_cu_clienti_falsi(self):
        fake = FakeClient('claude-haiku-5-5', [
            clients.Reply(reply_json('confident', 'romanChair'), 1500, 200),
            clients.Reply(reply_json('none', None, [], 0.9), 1500, 100),
        ])
        out_dir = self.dir / 'rezultate'
        with mock.patch.object(run_eval, 'build_clients', return_value=[fake]) as build:
            code, out, _ = self.run_main('--models', 'haiku', '--project', 'forma-vision-eval', '--yes',
                                         '--out', str(out_dir))
        self.assertEqual(code, 0)
        build.assert_called_once_with(['haiku'], 'forma-vision-eval', 'eu', 'low')
        self.assertEqual(len(fake.calls), 2)
        self.assertTrue(all(image.startswith(b'\xff\xd8') for image, _ in fake.calls))
        report_file = next(out_dir.glob('raport-*.md'))
        lines = next(out_dir.glob('rezultate-*.jsonl')).read_text(encoding='utf-8').splitlines()
        self.assertEqual([json.loads(l)['rezultat'] for l in lines], ['sigur_corect', 'nimic_corect'])
        self.assertIn('| claude-haiku-5-5 | 2/2 (100%)', report_file.read_text(encoding='utf-8'))
        self.assertIn('Raportul:', out)

    def test_fara_confirmare_nu_trimite_nimic(self):
        fake = FakeClient('claude-haiku-5-5', [])
        with mock.patch.object(run_eval, 'build_clients', return_value=[fake]), \
                mock.patch('builtins.input', return_value='n'):
            code, out, _ = self.run_main('--models', 'haiku', '--project', 'forma-vision-eval')
        self.assertEqual(code, 1)
        self.assertIn('N-am trimis nimic', out)
        self.assertEqual(fake.calls, [])


if __name__ == '__main__':
    unittest.main()
