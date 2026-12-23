"""Cele 21 de tipuri de echipament, exact ca `EquipmentType` din aplicație.

Fiecare tip are numele din aplicație (pentru raport) și o descriere în engleză pentru prompt, ca
modelul să deosebească aparatele care seamănă (bară dreaptă / EZ, bancă plată / reglabilă,
scripete de sală / de perete).
"""

from __future__ import annotations

from dataclasses import dataclass


@dataclass(frozen=True)
class EquipmentKind:
    wire: str
    name_ro: str
    prompt: str


KINDS: tuple[EquipmentKind, ...] = (
    EquipmentKind('chestPressMachine', 'Presă piept',
                  'seated chest press machine (selectorized weight stack, push handles forward)'),
    EquipmentKind('shoulderPressMachine', 'Presă umeri',
                  'seated shoulder press machine (weight stack, push handles overhead)'),
    EquipmentKind('latPulldownMachine', 'Aparat tras la piept',
                  'lat pulldown machine (seat with thigh pads, long bar pulled down from above)'),
    EquipmentKind('seatedRowMachine', 'Aparat ramat',
                  'seated row machine (seat with chest pad, handles pulled towards the torso)'),
    EquipmentKind('cableStation', 'Scripete cu cablu',
                  'gym cable station / cable crossover with adjustable pulleys and weight stacks'),
    EquipmentKind('legPressMachine', 'Presă picioare',
                  'leg press machine (45° sled or horizontal, feet push a platform)'),
    EquipmentKind('legExtensionMachine', 'Aparat extensii picioare',
                  'leg extension machine (seated, pad in front of the shins)'),
    EquipmentKind('legCurlMachine', 'Aparat flexii picioare',
                  'leg curl machine (lying or seated, pad behind the ankles)'),
    EquipmentKind('adjustableBench', 'Bancă reglabilă',
                  'adjustable weight bench (backrest can incline)'),
    EquipmentKind('flatBench', 'Bancă plată',
                  'flat fixed weight bench (no adjustable backrest)'),
    EquipmentKind('dumbbells', 'Gantere',
                  'fixed-weight dumbbells (one or several pairs, often on a rack)'),
    EquipmentKind('adjustableDumbbells', 'Gantere reglabile',
                  'adjustable dumbbells (spin-lock handles with plates, or selector dumbbells in a cradle)'),
    EquipmentKind('barbell', 'Bară dreaptă',
                  'straight barbell (Olympic or standard), with or without plates'),
    EquipmentKind('ezBar', 'Bară EZ',
                  'EZ curl bar (zig-zag bent handle), with or without plates'),
    EquipmentKind('powerRack', 'Rack cu bară de tracțiuni',
                  'power rack / half rack with J-hooks, safety arms and a pull-up bar on top'),
    EquipmentKind('wallCable', 'Scripete de perete',
                  'wall-mounted cable pulley for home use, high and low pulley, plates loaded on a pin'),
    EquipmentKind('romanChair', 'Bancă romană 45°',
                  'roman chair / 45° hyperextension bench (hip pad and ankle rollers)'),
    EquipmentKind('benchLegAttachment', 'Atașament picioare la bancă',
                  'leg extension/curl attachment fitted to the end of a home bench, plates loaded on a pin'),
    EquipmentKind('abWheel', 'Roată pentru abdomen',
                  'ab wheel / ab roller (a small wheel with two handles)'),
    EquipmentKind('resistanceBands', 'Benzi elastice',
                  'resistance bands / loop bands (e.g. for assisted pull-ups)'),
    EquipmentKind('exerciseBike', 'Bicicletă',
                  'stationary exercise bike (upright, recumbent or spin bike)'),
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
