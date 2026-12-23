"""Promptul comun, schema răspunsului și validarea lui.

Toate modelele primesc exact același text de sistem și același text lângă poză. Schema e cerută
fiecărui furnizor (răspuns JSON cu schemă), dar scriptul o verifică oricum: un răspuns care nu
respectă regulile de mai jos e numărat „invalid”, nu ghicit.
"""

from __future__ import annotations

import json
import math
from dataclasses import dataclass, field

from catalog import KINDS, TYPES

CONFIDENT = 'confident'
UNSURE = 'unsure'
NONE = 'none'
STATUSES = (CONFIDENT, UNSURE, NONE)

MAX_ALTERNATIVES = 3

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

_TYPE_LINES = '\n'.join(f'- {k.wire}: {k.prompt}' for k in KINDS)

SYSTEM_PROMPT = f"""You identify fitness equipment in a photo taken by a beginner with a phone, so a training app can plan exercises for the equipment they have.

Answer for the ONE main piece of equipment: the one the photo is clearly about (usually centered and largest). Use only these types:
{_TYPE_LINES}

Rules:
- "confident": you are sure which type it is. Set "type" to it, "alternatives" to [] and "confidence" between 0.6 and 1.
- "unsure": the equipment is one of the types above but you cannot tell which of 2 or 3 of them (for example barbell vs ezBar, or flatBench vs adjustableBench). Put those types in "alternatives", most likely first, set "type" to the first one and "confidence" below 0.6.
- "none": there is no equipment from the list (an empty room, a person only, or equipment the list does not contain). Set "type" to null, "alternatives" to [] and "confidence" to your certainty that nothing from the list is shown.
- Never invent a type that is not in the list. Do not guess from the room: judge only the equipment you can see.

Reply with the JSON object only."""


def user_prompt(profile: str | None) -> str:
    """Textul de lângă poză. Profilul (sală / acasă) e cunoscut în aplicație, deci îl dăm și aici."""
    if profile == 'sala':
        return 'Photo taken in a gym. Which equipment is it?'
    if profile == 'acasa':
        return 'Photo taken at home. Which equipment is it?'
    return 'Which equipment is it?'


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
