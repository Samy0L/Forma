"""Prețurile pe endpoint-ul multi-regiune „eu” (USD pe 1M tokeni), pentru costul din raport.

Verifică-le înainte de rulare: se schimbă. Costul din raport = tokenii raportați de fiecare
răspuns × aceste prețuri; gândirea modelului se plătește ca ieșire.
"""

from __future__ import annotations

from dataclasses import dataclass


@dataclass(frozen=True)
class Price:
    input_per_m: float
    output_per_m: float
    source: str
    checked: str


PRICES: dict[str, Price] = {
    # Vertex AI, „Partner Models Pricing”: multi-regiune / regional = global + 10%.
    'claude-haiku-5-5': Price(0.11, 0.55, 'https://cloud.google.com/model-garden/partner-models/pricing', '23.12.2026'),
    'claude-sonnet-5-5': Price(2.20, 11.00, 'https://cloud.google.com/model-garden/partner-models/pricing', '23.12.2026'),
    # Prețul standard (text, sub 200K tokeni), preluat de pe modelavailability.com din pagina de
    # prețuri Google; de confirmat pe https://cloud.google.com/vertex-ai/generative-ai/pricing.
    'gemini-3.8-flash': Price(0.82, 4.13, 'https://modelavailability.com/models/google/gemini-3-8-flash', '23.12.2026'),
}


def cost_usd(model: str, input_tokens: int, output_tokens: int) -> float:
    price = PRICES[model]
    return (input_tokens * price.input_per_m + output_tokens * price.output_per_m) / 1_000_000


# Pentru estimarea dinainte de rulare: o poză de 1024 px ≈ 1 400 de tokeni de imagine, plus ~800 de
# tokeni de prompt; răspunsul cu gândire scurtă, ~500. E doar un ordin de mărime.
ESTIMATE_INPUT_TOKENS = 2_200
ESTIMATE_OUTPUT_TOKENS = 500


def estimate_usd(model: str, photos: int) -> float:
    return photos * cost_usd(model, ESTIMATE_INPUT_TOKENS, ESTIMATE_OUTPUT_TOKENS)
