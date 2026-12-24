"""Cele 21 de tipuri de echipament, exact ca `EquipmentType` din aplicație.

Vin din fișierul comun (vezi `spec.py`). Fiecare tip are numele din aplicație (pentru raport) și o descriere în engleză pentru prompt, ca
modelul să deosebească aparatele care seamănă (bară dreaptă / EZ, bancă plată / reglabilă,
scripete de sală / de perete).
"""

from __future__ import annotations

from dataclasses import dataclass

from spec import SPEC


@dataclass(frozen=True)
class EquipmentKind:
    wire: str
    name_ro: str
    prompt: str


KINDS: tuple[EquipmentKind, ...] = tuple(
    EquipmentKind(t['id'], t['name_ro'], t['prompt']) for t in SPEC['types']
)

TYPES: tuple[str, ...] = tuple(k.wire for k in KINDS)

# Eticheta pentru o poză fără niciun aparat din listă (sau cu un aparat pe care aplicația nu-l știe).
NONE_LABEL = 'nimic'

PROFILES = ('sala', 'acasa')

_BY_WIRE = {k.wire: k for k in KINDS}


def name_ro(wire: str) -> str:
    if wire == NONE_LABEL:
        return 'Nimic (fără aparat din listă)'
    kind = _BY_WIRE.get(wire)
    return kind.name_ro if kind else wire
