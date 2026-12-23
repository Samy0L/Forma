"""Setul de poze: un folder din afara repo-ului, cu `etichete.csv` lângă poze.

`etichete.csv` (UTF-8, cu antet):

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
        raise DatasetError(f'Lipsește {LABELS_FILE} în {folder}')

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
