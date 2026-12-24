"""Promptul comun, schema răspunsului și validarea lui.

Toate modelele primesc exact același text de sistem și același text lângă poză, din fișierul comun
cu funcția `recognize-equipment` (vezi `spec.py`). Schema e cerută fiecărui furnizor (răspuns JSON
cu schemă), dar scriptul o verifică oricum: un răspuns care nu respectă regulile e numărat
„invalid”, nu ghicit. Funcția aplică aceleași reguli; amândouă trec cazurile din fișierul comun.
"""

from __future__ import annotations

import json
import math
from dataclasses import dataclass, field

from catalog import KINDS, TYPES
from spec import SPEC

CONFIDENT = 'confident'
UNSURE = 'unsure'
NONE = 'none'
STATUSES = (CONFIDENT, UNSURE, NONE)
assert list(STATUSES) == SPEC['statuses']

MAX_ALTERNATIVES: int = SPEC['max_alternatives']

SCHEMA: dict = {
    'type': 'object',
    'properties': {
        'status': {'type': 'string', 'enum': list(STATUSES)},
        'type': {'anyOf': [{'type': 'string', 'enum': list(TYPES)}, {'type': 'null'}]},
        'alternatives': {'type': 'array', 'items': {'type': 'string', 'enum': list(TYPES)}},
        'confidence': {'type': 'number'},
    },
    'required': ['status', 'type', 'alternatives', 'confidence'],
    'additionalProperties': False,
}

_TYPE_LINES = '\n'.join(SPEC['type_line'].replace('{id}', k.wire).replace('{prompt}', k.prompt) for k in KINDS)

SYSTEM_PROMPT = '\n'.join(SPEC['system_prompt']).replace('{types}', _TYPE_LINES)


def user_prompt(profile: str | None) -> str:
    """Textul de lângă poză. Profilul (sală / acasă) e cunoscut în aplicație, deci îl dăm și aici."""
    texts = SPEC['user_prompt']
    return texts[profile] if profile in ('sala', 'acasa') else texts['default']


@dataclass(frozen=True)
class Answer:
    status: str
    type: str | None
    alternatives: tuple[str, ...] = field(default_factory=tuple)
    confidence: float = 0.0


class InvalidAnswer(ValueError):
    """Răspunsul nu e JSON sau nu respectă regulile; mesajul spune de ce (în română)."""


def parse_answer(text: str | None) -> Answer:
    if text is None or not text.strip():
        raise InvalidAnswer('răspuns gol')
    raw = text.strip()
    # Unele modele pun JSON-ul între ``` chiar și cu schemă; îl acceptăm, conținutul se verifică oricum.
    if raw.startswith('```'):
        raw = raw.strip('`')
        if raw.lower().startswith('json'):
            raw = raw[4:]
    try:
        data = json.loads(raw)
    except json.JSONDecodeError as e:
        raise InvalidAnswer(f'nu e JSON ({e.msg})') from e
    if not isinstance(data, dict):
        raise InvalidAnswer('nu e un obiect JSON')
    expected = set(SCHEMA['required'])
    if set(data) != expected:
        raise InvalidAnswer(f'câmpuri greșite: {sorted(data)}')

    status = data['status']
    kind = data['type']
    alternatives = data['alternatives']
    confidence = data['confidence']

    if status not in STATUSES:
        raise InvalidAnswer(f'status necunoscut: {status!r}')
    if kind is not None and kind not in TYPES:
        raise InvalidAnswer(f'tip necunoscut: {kind!r}')
    if not isinstance(alternatives, list) or any(a not in TYPES for a in alternatives):
        raise InvalidAnswer(f'variante greșite: {alternatives!r}')
    if len(set(alternatives)) != len(alternatives):
        raise InvalidAnswer('variante repetate')
    if isinstance(confidence, bool) or not isinstance(confidence, (int, float)) or not math.isfinite(confidence):
        raise InvalidAnswer(f'încredere greșită: {confidence!r}')
    if not 0 <= confidence <= 1:
        raise InvalidAnswer(f'încredere în afara 0–1: {confidence}')

    if status == CONFIDENT:
        if kind is None:
            raise InvalidAnswer('„confident” fără tip')
        if alternatives:
            raise InvalidAnswer('„confident” cu variante')
    elif status == UNSURE:
        if not 2 <= len(alternatives) <= MAX_ALTERNATIVES:
            raise InvalidAnswer(f'„unsure” cere 2–{MAX_ALTERNATIVES} variante, nu {len(alternatives)}')
        if kind is not None and kind not in alternatives:
            raise InvalidAnswer('„unsure”: tipul nu e printre variante')
        kind = kind or alternatives[0]
    else:
        if kind is not None or alternatives:
            raise InvalidAnswer('„none” cu tip sau variante')

    return Answer(status=status, type=kind, alternatives=tuple(alternatives), confidence=float(confidence))
