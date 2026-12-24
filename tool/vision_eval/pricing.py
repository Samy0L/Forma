"""Prețurile pe endpoint-ul multi-regiune „eu” (USD pe 1M tokeni), pentru costul din raport.

Verifică-le înainte de rulare: se schimbă. Costul din raport = tokenii raportați de fiecare
răspuns × aceste prețuri; gândirea modelului se plătește ca ieșire.
"""

from __future__ import annotations

from dataclasses import dataclass
from datetime import date

PARTNER_PRICING = 'https://cloud.google.com/model-garden/partner-models/pricing'
GEMINI_PRICING = 'https://cloud.google.com/model-garden/pricing'
CHECKED = '23.12.2026'
# Gemini 3.8 Flash are preț introductiv până la această zi inclusiv, apoi prețul standard.
GEMINI_INTRO_UNTIL = date(2026, 12, 31)


@dataclass(frozen=True)
class Price:
    input_per_m: float
    output_per_m: float
    source: str
    checked: str
    note: str = ''


def prices_for(day: date) -> dict[str, Price]:
    """Prețurile valabile în ziua `day`, pe „eu” (Google: „Non-global”, adică global + 10%)."""
    if day <= GEMINI_INTRO_UNTIL:
        gemini = Price(0.825, 4.125, GEMINI_PRICING, CHECKED, 'preț introductiv, până la 31.12.2026')
    else:
        gemini = Price(1.65, 8.25, GEMINI_PRICING, CHECKED, 'preț standard, de la 1.01.2027')
    return {
        'claude-haiku-5-5': Price(0.11, 0.55, PARTNER_PRICING, CHECKED),
        'claude-sonnet-5-6': Price(2.20, 11.00, PARTNER_PRICING, CHECKED),
        'gemini-3.8-flash': gemini,
    }


PRICES: dict[str, Price] = prices_for(date.today())


def cost_usd(model: str, input_tokens: int, output_tokens: int) -> float:
    price = PRICES[model]
    return (input_tokens * price.input_per_m + output_tokens * price.output_per_m) / 1_000_000


# Pentru estimarea dinainte de rulare: o poză de 1024 px ≈ 1 400 de tokeni de imagine, plus ~800 de
# tokeni de prompt; răspunsul cu gândire scurtă, ~500. E doar un ordin de mărime.
ESTIMATE_INPUT_TOKENS = 2_200
ESTIMATE_OUTPUT_TOKENS = 500


def estimate_usd(model: str, photos: int) -> float:
    return photos * cost_usd(model, ESTIMATE_INPUT_TOKENS, ESTIMATE_OUTPUT_TOKENS)
