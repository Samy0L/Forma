"""Rularea pe set și cifrele din raport. Fără SDK-uri: clienții vin din afară (reali sau falși)."""

from __future__ import annotations

import math
import statistics
import time
from collections import Counter
from dataclasses import dataclass, field
from typing import Callable, Iterable

from answer import CONFIDENT, NONE, UNSURE, Answer, InvalidAnswer, parse_answer, user_prompt
from catalog import NONE_LABEL
from clients import ModelClient
from dataset import Sample
from pricing import cost_usd

# Ce s-a întâmplat cu o poză la un model.
CORRECT = 'sigur_corect'
WRONG = 'sigur_gresit'
UNSURE_HIT = 'nesigur_cu_varianta_buna'
UNSURE_MISS = 'nesigur_fara_varianta_buna'
NONE_CORRECT = 'nimic_corect'
NONE_MISS = 'nimic_gresit'
INVALID = 'invalid'
REFUSAL = 'refuz'
ERROR = 'eroare'

FAILURES = (INVALID, REFUSAL, ERROR)
# Ce poate folosi aplicația: sigur și corect, nesigur cu varianta bună (omul alege la „Confirmă”),
# „nimic” când chiar nu e nimic.
USEFUL = (CORRECT, UNSURE_HIT, NONE_CORRECT)


@dataclass(frozen=True)
class Result:
    model: str
    file: str
    label: str
    profile: str | None
    outcome: str
    answer: Answer | None
    detail: str | None
    input_tokens: int
    output_tokens: int
    cost: float
    seconds: float

    def to_json(self) -> dict:
        return {
            'model': self.model,
            'fisier': self.file,
            'eticheta': self.label,
            'profil': self.profile,
            'rezultat': self.outcome,
            'status': self.answer.status if self.answer else None,
            'tip': self.answer.type if self.answer else None,
            'variante': list(self.answer.alternatives) if self.answer else [],
            'incredere': self.answer.confidence if self.answer else None,
            'detalii': self.detail,
            'tokeni_intrare': self.input_tokens,
            'tokeni_iesire': self.output_tokens,
            'cost_usd': round(self.cost, 8),
            'secunde': round(self.seconds, 3),
        }


def classify_outcome(answer: Answer, label: str) -> str:
    if answer.status == CONFIDENT:
        return CORRECT if answer.type == label else WRONG
    if answer.status == UNSURE:
        return UNSURE_HIT if label in answer.alternatives else UNSURE_MISS
    return NONE_CORRECT if label == NONE_LABEL else NONE_MISS


def _short(error: BaseException) -> str:
    text = f'{type(error).__name__}: {error}'
    return text if len(text) <= 300 else text[:297] + '...'


def evaluate(
    samples: Iterable[tuple[Sample, bytes]],
    clients: list[ModelClient],
    clock: Callable[[], float] = time.perf_counter,
    on_progress: Callable[[int, Sample], None] | None = None,
) -> tuple[list[Result], bool]:
    """Fiecare poză, la fiecare model, pe rând. Întoarce rezultatele și dacă rularea a fost oprită (Ctrl+C)."""
    results: list[Result] = []
    try:
        for index, (sample, image) in enumerate(samples, start=1):
            if on_progress:
                on_progress(index, sample)
            text = user_prompt(sample.profile)
            for client in clients:
                start = clock()
                try:
                    reply = client.classify(image, text)
                except Exception as e:  # noqa: BLE001 - orice eroare a unui apel se notează, rularea continuă
                    results.append(Result(client.model, sample.file, sample.label, sample.profile, ERROR, None,
                                          _short(e), 0, 0, 0.0, clock() - start))
                    continue
                seconds = clock() - start
                cost = cost_usd(client.model, reply.input_tokens, reply.output_tokens)
                answer: Answer | None = None
                detail: str | None = None
                if reply.refusal is not None:
                    outcome, detail = REFUSAL, reply.refusal
                else:
                    try:
                        answer = parse_answer(reply.text)
                        outcome = classify_outcome(answer, sample.label)
                    except InvalidAnswer as e:
                        outcome, detail = INVALID, str(e)
                results.append(Result(client.model, sample.file, sample.label, sample.profile, outcome, answer,
                                      detail, reply.input_tokens, reply.output_tokens, cost, seconds))
    except KeyboardInterrupt:
        return results, True
    return results, False


@dataclass
class LabelStats:
    photos: int = 0
    outcomes: Counter = field(default_factory=Counter)


@dataclass
class ModelStats:
    model: str
    calls: int
    outcomes: Counter
    by_label: dict[str, LabelStats]
    # Tip prezis sigur -> (de câte ori, de câte ori corect).
    predicted: dict[str, tuple[int, int]]
    confusions: Counter
    failures: list[tuple[str, str, str]]
    total_cost: float
    mean_cost: float
    mean_seconds: float | None
    median_seconds: float | None
    p90_seconds: float | None

    def rate(self, *outcomes: str) -> float:
        return sum(self.outcomes[o] for o in outcomes) / self.calls if self.calls else 0.0


def percentile(values: list[float], fraction: float) -> float | None:
    """Rangul cel mai apropiat: p90 dintr-o listă de 10 e a 9-a valoare."""
    if not values:
        return None
    ordered = sorted(values)
    rank = max(1, math.ceil(fraction * len(ordered)))
    return ordered[rank - 1]


def summarize(results: list[Result], model: str) -> ModelStats:
    rows = [r for r in results if r.model == model]
    outcomes = Counter(r.outcome for r in rows)
    by_label: dict[str, LabelStats] = {}
    predicted_counts: Counter = Counter()
    predicted_correct: Counter = Counter()
    confusions: Counter = Counter()
    failures: list[tuple[str, str, str]] = []
    for r in rows:
        stats = by_label.setdefault(r.label, LabelStats())
        stats.photos += 1
        stats.outcomes[r.outcome] += 1
        if r.answer and r.answer.status == CONFIDENT:
            predicted_counts[r.answer.type] += 1
            if r.outcome == CORRECT:
                predicted_correct[r.answer.type] += 1
        if r.outcome == WRONG:
            confusions[(r.label, r.answer.type)] += 1
        elif r.outcome == NONE_MISS:
            confusions[(r.label, NONE_LABEL)] += 1
        elif r.outcome == UNSURE_MISS:
            confusions[(r.label, 'nesigur: ' + ' / '.join(r.answer.alternatives))] += 1
        elif r.outcome in FAILURES:
            failures.append((r.file, r.outcome, r.detail or ''))
    timed = [r.seconds for r in rows if r.outcome != ERROR]
    total_cost = sum(r.cost for r in rows)
    return ModelStats(
        model=model,
        calls=len(rows),
        outcomes=outcomes,
        by_label=dict(sorted(by_label.items())),
        predicted={t: (predicted_counts[t], predicted_correct[t]) for t in sorted(predicted_counts)},
        confusions=confusions,
        failures=failures,
        total_cost=total_cost,
        mean_cost=total_cost / len(rows) if rows else 0.0,
        mean_seconds=statistics.fmean(timed) if timed else None,
        median_seconds=statistics.median(timed) if timed else None,
        p90_seconds=percentile(timed, 0.9),
    )
