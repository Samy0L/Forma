"""Raportul în Markdown, în română."""

from __future__ import annotations

from collections import Counter

from catalog import name_ro
from evaluation import (
    CORRECT, ERROR, FAILURES, INVALID, NONE_CORRECT, NONE_MISS, REFUSAL, UNSURE_HIT, UNSURE_MISS, USEFUL, WRONG,
    ModelStats,
)
from pricing import PRICES


def _pct(part: int, whole: int) -> str:
    if not whole:
        return '–'
    return f'{part}/{whole} ({round(100 * part / whole)}%)'


def _seconds(value: float | None) -> str:
    return '–' if value is None else f'{value:.1f} s'


def _usd(value: float) -> str:
    return f'${value:.5f}' if value < 0.01 else f'${value:.4f}'


def _cell(text: str) -> str:
    return text.replace('|', '\\|').replace('\n', ' ')


def render_report(
    stats: list[ModelStats],
    *,
    when: str,
    region: str,
    effort: str,
    photos: int,
    profiles: Counter,
    interrupted: bool = False,
) -> str:
    out: list[str] = []
    add = out.append
    add('# Recunoașterea aparatelor: măsurătoare pe poze reale')
    add('')
    add(f'- **Data:** {when}')
    add(f'- **Endpoint:** Vertex AI, multi-regiunea „{region}”')
    add(f'- **Efort / nivel de gândire:** {effort}, la toate modelele')
    profile_text = ', '.join(f'{name or "fără profil"}: {count}' for name, count in sorted(profiles.items(), key=lambda kv: kv[0] or ''))
    add(f'- **Poze:** {photos} ({profile_text})')
    add('- **Poza trimisă:** latura lungă de cel mult 1024 px, JPEG fără EXIF, ca în aplicație')
    if interrupted:
        add('')
        add('> **Rulare oprită înainte de final** (Ctrl+C): cifrele acoperă doar pozele parcurse.')
    add('')
    add('## Pe scurt')
    add('')
    add('„Util” = ce poate folosi aplicația: sigur și corect, nesigur cu varianta bună printre variante '
        '(omul alege la „Confirmă”) și „nimic” când chiar nu e niciun aparat.')
    add('')
    add('| Model | Util | Sigur și corect | Nesigur | din care cu varianta bună | Sigur, dar greșit | „Nimic” greșit '
        '| Invalid / refuz / eroare | Cost mediu pe poză | Timp mediu | Mediana | p90 |')
    add('|---|---|---|---|---|---|---|---|---|---|---|---|')
    for s in stats:
        unsure = s.outcomes[UNSURE_HIT] + s.outcomes[UNSURE_MISS]
        add(f'| {s.model} '
            f'| {_pct(sum(s.outcomes[o] for o in USEFUL), s.calls)} '
            f'| {_pct(s.outcomes[CORRECT], s.calls)} '
            f'| {_pct(unsure, s.calls)} '
            f'| {_pct(s.outcomes[UNSURE_HIT], unsure)} '
            f'| {_pct(s.outcomes[WRONG], s.calls)} '
            f'| {_pct(s.outcomes[NONE_MISS], s.calls)} '
            f'| {_pct(sum(s.outcomes[o] for o in FAILURES), s.calls)} '
            f'| {_usd(s.mean_cost)} '
            f'| {_seconds(s.mean_seconds)} | {_seconds(s.median_seconds)} | {_seconds(s.p90_seconds)} |')
    add('')
    add('Costul total al rulării: ' + ', '.join(f'{s.model} {_usd(s.total_cost)}' for s in stats) + '.')

    for s in stats:
        add('')
        add(f'## {s.model}')
        add('')
        add('### Pe fiecare tip (eticheta din CSV)')
        add('')
        add('| Tip | Poze | Sigur și corect | Nesigur, cu varianta bună | Nesigur, fără ea | „Nimic” '
            '| Sigur, dar greșit | Invalid / refuz / eroare |')
        add('|---|---|---|---|---|---|---|---|')
        for label, ls in s.by_label.items():
            o = ls.outcomes
            add(f'| {_cell(name_ro(label))} (`{label}`) | {ls.photos} '
                f'| {_pct(o[CORRECT] + o[NONE_CORRECT], ls.photos)} '
                f'| {_pct(o[UNSURE_HIT], ls.photos)} | {_pct(o[UNSURE_MISS], ls.photos)} '
                f'| {_pct(o[NONE_CORRECT] + o[NONE_MISS], ls.photos)} '
                f'| {_pct(o[WRONG], ls.photos)} '
                f'| {_pct(sum(o[f] for f in FAILURES), ls.photos)} |')
        add('')
        add('Pentru `nimic`, „Sigur și corect” înseamnă că modelul a spus „nimic”.')
        add('')
        add('### Precizia tipurilor spuse sigur')
        add('')
        add('Când modelul spune sigur „X”, cât de des chiar e X.')
        add('')
        if s.predicted:
            add('| Tip spus sigur | De câte ori | Corect |')
            add('|---|---|---|')
            for kind, (count, right) in s.predicted.items():
                add(f'| {_cell(name_ro(kind))} (`{kind}`) | {count} | {_pct(right, count)} |')
        else:
            add('Niciun răspuns sigur.')
        add('')
        add('### Cu ce confundă')
        add('')
        if s.confusions:
            add('| Era | A spus | De câte ori |')
            add('|---|---|---|')
            for (label, said), count in s.confusions.most_common(15):
                said_text = said if said.startswith('nesigur: ') else f'{name_ro(said)} (`{said}`)'
                add(f'| {_cell(name_ro(label))} (`{label}`) | {_cell(said_text)} | {count} |')
        else:
            add('Nicio confuzie.')
        if s.failures:
            add('')
            add('### Răspunsuri invalide, refuzuri și erori')
            add('')
            names = {INVALID: 'invalid', REFUSAL: 'refuz', ERROR: 'eroare'}
            for file, outcome, detail in s.failures[:20]:
                add(f'- `{_cell(file)}`: {names[outcome]}, {_cell(detail)}')
            if len(s.failures) > 20:
                add(f'- … încă {len(s.failures) - 20}')

    add('')
    add('## Prețurile folosite (USD pe 1M tokeni, multi-regiunea UE)')
    add('')
    add('| Model | Intrare | Ieșire (cu gândirea) | Sursa | Verificat |')
    add('|---|---|---|---|---|')
    for s in stats:
        p = PRICES[s.model]
        note = f' ({p.note})' if p.note else ''
        add(f'| {s.model} | {_usd(p.input_per_m)} | {_usd(p.output_per_m)} | {p.source}{note} | {p.checked} |')
    add('')
    add('Costul vine din tokenii raportați de fiecare răspuns (inclusiv cele invalide sau refuzate, care se plătesc '
        'și ele). Timpul e măsurat de la trimitere până la răspuns, de pe calculatorul tău, deci include rețeaua.')
    add('')
    return '\n'.join(out)


def _usd(value: float) -> str:
    """$2.20, $0.825: două zecimale, trei doar când prețul le are."""
    text = f'{value:.3f}'
    return '$' + (text[:-1] if text.endswith('0') else text)
