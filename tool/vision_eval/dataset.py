"""Setul de poze: un folder din afara repo-ului. Etichetele vin în unul din două feluri.

1. **Din foldere** (scriptul scrie singur `etichete.csv`):

       <folder>/acasa/romanChair/IMG_0412.jpg
       <folder>/acasa/nimic/camera_goala.jpg
       <folder>/sala/latPulldownMachine/sala_04.jpg

   Primul nivel e profilul (`acasa` sau `sala`), al doilea tipul (unul din cele 21 de id-uri sau
   `nimic`). Orice alt folder, sau o poză în afara unui folder de tip, oprește rularea.

2. **Scris de mână**, `etichete.csv` (UTF-8, cu antet), când nu există foldere `acasa` / `sala`:

       fisier,tip,profil
       banca_romana_1.jpg,romanChair,acasa
       sala_04.jpg,latPulldownMachine,sala
       camera_goala.jpg,nimic,

   - `fisier`: numele pozei din același folder (sau dintr-un subfolder al lui);
   - `tip`: unul din cele 21 de tipuri (ca în aplicație) sau `nimic`;
   - `profil` (opțional): `sala`, `acasa` sau gol.
"""
from __future__ import annotations

import csv
from dataclasses import dataclass
from pathlib import Path

from catalog import NONE_LABEL, PROFILES, TYPES

LABELS_FILE = 'etichete.csv'
# Unde se mută un `etichete.csv` diferit de cel generat din foldere, ca să nu se piardă nimic.
PREVIOUS_LABELS_FILE = 'etichete.vechi.csv'
# Fișiere de sistem ignorate în foldere.
IGNORED_FILES = ('desktop.ini', 'thumbs.db', '.ds_store')
IMAGE_SUFFIXES = ('.jpg', '.jpeg', '.png', '.webp')

# tool/vision_eval/dataset.py -> rădăcina repo-ului.
REPO_ROOT = Path(__file__).resolve().parents[2]


class DatasetError(ValueError):
    """Setul nu poate fi folosit; mesajul spune toate problemele găsite."""


@dataclass(frozen=True)
class Sample:
    path: Path
    file: str
    label: str
    profile: str | None


def is_inside(path: Path, root: Path) -> bool:
    try:
        path.resolve().relative_to(root.resolve())
    except ValueError:
        return False
    return True


def ensure_outside_repo(path: Path, what: str, repo_root: Path = REPO_ROOT) -> None:
    if is_inside(path, repo_root):
        raise DatasetError(f'{what} e în repo ({path}). Pozele și rezultatele stau doar în afara lui.')


def _column(row: dict, *names: str) -> str:
    for name in names:
        if name in row and row[name] is not None:
            return row[name].strip()
    return ''


def load_dataset(folder: Path, repo_root: Path = REPO_ROOT) -> list[Sample]:
    folder = folder.resolve()
    if not folder.is_dir():
        raise DatasetError(f'Folderul nu există: {folder}')
    ensure_outside_repo(folder, 'Folderul cu poze', repo_root)
    labels = folder / LABELS_FILE
    if not labels.is_file():
        raise DatasetError(f'Lipsește {LABELS_FILE} în {folder}. Pune pozele în <profil>/<tip>/ '
                           f'(acasa/romanChair/…) și scriptul îl scrie singur, sau scrie-l de mână.')

    problems: list[str] = []
    samples: list[Sample] = []
    seen: set[str] = set()
    with labels.open(encoding='utf-8-sig', newline='') as f:
        reader = csv.DictReader(f)
        headers = {h.strip().lower() for h in (reader.fieldnames or [])}
        if not ({'fisier', 'fișier'} & headers) or 'tip' not in headers:
            raise DatasetError(f'{LABELS_FILE}: antetul trebuie să fie „fisier,tip[,profil]”')
        for line, row in enumerate(reader, start=2):
            row = {(k or '').strip().lower(): v for k, v in row.items()}
            file = _column(row, 'fisier', 'fișier')
            label = _column(row, 'tip')
            profile = _column(row, 'profil').lower() or None
            if not file and not label:
                continue
            where = f'rândul {line}'
            if not file:
                problems.append(f'{where}: lipsește fișierul')
                continue
            path = (folder / file).resolve()
            if not is_inside(path, folder):
                problems.append(f'{where}: „{file}” iese din folder')
                continue
            if file in seen:
                problems.append(f'{where}: „{file}” apare de două ori')
                continue
            seen.add(file)
            if not path.is_file():
                problems.append(f'{where}: „{file}” nu există')
            elif path.suffix.lower() not in IMAGE_SUFFIXES:
                problems.append(f'{where}: „{file}” nu e JPEG, PNG sau WebP (HEIC: convertește-o întâi în JPEG)')
            if label != NONE_LABEL and label not in TYPES:
                problems.append(f'{where}: tip necunoscut „{label}”')
            if profile is not None and profile not in PROFILES:
                problems.append(f'{where}: profil necunoscut „{profile}” (sala, acasa sau gol)')
            samples.append(Sample(path=path, file=file, label=label, profile=profile))

    if problems:
        raise DatasetError(f'{LABELS_FILE} are {len(problems)} probleme:\n- ' + '\n- '.join(problems))
    if not samples:
        raise DatasetError(f'{LABELS_FILE} nu are nicio poză')
    return samples


@dataclass(frozen=True)
class GeneratedLabels:
    rows: int
    written: bool
    previous: Path | None


def _visible(path: Path) -> bool:
    return not path.name.startswith('.') and path.name.lower() not in IGNORED_FILES


def _children(path: Path) -> list[Path]:
    return sorted((p for p in path.iterdir() if _visible(p)), key=lambda p: p.name.lower())


def _canonical(name: str, known: tuple[str, ...]) -> str | None:
    """Numele exact din listă; literele mari sau mici nu contează (Windows nu le deosebește)."""
    lowered = name.lower()
    return next((k for k in known if k.lower() == lowered), None)


def labels_from_folders(folder: Path, repo_root: Path = REPO_ROOT) -> GeneratedLabels | None:
    """Dacă `folder` are subfoldere `acasa` / `sala`, scrie `etichete.csv` din structura lor.

    Întoarce `None` când nu e cazul (etichetele vin dintr-un CSV scris de mână). Un `etichete.csv`
    existent și diferit e mutat întâi în `etichete.vechi.csv`.
    """
    folder = folder.resolve()
    if not folder.is_dir():
        raise DatasetError(f'Folderul nu există: {folder}')
    ensure_outside_repo(folder, 'Folderul cu poze', repo_root)
    top = _children(folder)
    if not any(p.is_dir() and _canonical(p.name, PROFILES) for p in top):
        return None

    known_types = (*TYPES, NONE_LABEL)
    problems: list[str] = []
    rows: list[tuple[str, str, str]] = []
    unknown_kind = False
    for entry in top:
        if entry.is_file():
            if entry.suffix.lower() in IMAGE_SUFFIXES or entry.suffix.lower() == '.heic':
                problems.append(f'„{entry.name}” stă direct în folder: mut-o în <profil>/<tip>/')
            continue
        profile = _canonical(entry.name, PROFILES)
        if profile is None:
            problems.append(f'folder necunoscut „{entry.name}”: primul nivel e doar acasa sau sala')
            continue
        for kind_dir in _children(entry):
            where = f'{entry.name}/{kind_dir.name}'
            if kind_dir.is_file():
                problems.append(f'„{where}” stă direct în folderul profilului: mut-o în {entry.name}/<tip>/')
                continue
            kind = _canonical(kind_dir.name, known_types)
            if kind is None:
                problems.append(f'folder necunoscut „{where}”: al doilea nivel e tipul aparatului')
                unknown_kind = True
                continue
            for item in _children(kind_dir):
                relative = f'{entry.name}/{kind_dir.name}/{item.name}'
                if item.is_dir():
                    problems.append(f'folder neașteptat „{relative}”: în folderul tipului stau doar poze')
                elif item.suffix.lower() not in IMAGE_SUFFIXES:
                    problems.append(f'„{relative}” nu e JPEG, PNG sau WebP (HEIC: convertește-o întâi în JPEG)')
                else:
                    rows.append((relative, kind, profile))

    if problems:
        message = f'Structura folderelor are {len(problems)} probleme:\n- ' + '\n- '.join(problems)
        if unknown_kind:
            message += '\nTipurile valide: nimic, ' + ', '.join(TYPES) + '.'
        raise DatasetError(message)
    if not rows:
        raise DatasetError('Folderele acasa / sala nu au nicio poză.')

    content = 'fisier,tip,profil\n' + ''.join(f'{_csv_cell(f)},{k},{p}\n' for f, k, p in rows)
    labels = folder / LABELS_FILE
    previous: Path | None = None
    if labels.is_file():
        if labels.read_text(encoding='utf-8-sig') == content:
            return GeneratedLabels(rows=len(rows), written=False, previous=None)
        previous = folder / PREVIOUS_LABELS_FILE
        labels.replace(previous)
    labels.write_text(content, encoding='utf-8', newline='\n')
    return GeneratedLabels(rows=len(rows), written=True, previous=previous)


def _csv_cell(text: str) -> str:
    if any(c in text for c in ',"\n\r'):
        return '"' + text.replace('"', '""') + '"'
    return text

