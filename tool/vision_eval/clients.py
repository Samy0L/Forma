"""Clienții reali (Vertex AI, endpoint-ul multi-regiune „eu”) și verificările dinainte de apeluri.

- regiunea: doar „eu”; orice altceva, inclusiv din variabilele de mediu citite de SDK-uri, oprește
  scriptul;
- autentificarea: doar Application Default Credentials de la gcloud
  (`gcloud auth application-default login`); variabilele cu chei sau un cont de serviciu dintr-un
  fișier opresc scriptul. Niciun token nu se afișează.

SDK-urile se importă doar aici, la rularea reală: testele folosesc un client fals.
"""

from __future__ import annotations

import base64
import os
import re
from dataclasses import dataclass
from typing import Mapping, Protocol

from answer import SCHEMA, SYSTEM_PROMPT

ALLOWED_REGION = 'eu'

# Variabile pe care SDK-urile le-ar folosi în locul ADC (chei sau fișiere de chei).
FORBIDDEN_ENV = (
    'GOOGLE_APPLICATION_CREDENTIALS',
    'GOOGLE_API_KEY',
    'GEMINI_API_KEY',
    'ANTHROPIC_API_KEY',
    'ANTHROPIC_AUTH_TOKEN',
)
# Regiunea pe care SDK-urile ar citi-o din mediu dacă n-ar primi-o explicit.
REGION_ENV = ('CLOUD_ML_REGION', 'GOOGLE_CLOUD_LOCATION')

MODELS = {
    'haiku': 'claude-haiku-5-5',
    'sonnet': 'claude-sonnet-5-6',
    'gemini': 'gemini-3.8-flash',
}
EFFORTS = ('low', 'medium', 'high')
MAX_OUTPUT_TOKENS = 4_000

_PROJECT_ID = re.compile(r'^[a-z][a-z0-9-]{4,28}[a-z0-9]$')


class SetupError(RuntimeError):
    """Configurare refuzată; mesajul spune ce trebuie schimbat."""


def check_region(region: str, env: Mapping[str, str]) -> str:
    if region != ALLOWED_REGION:
        raise SetupError(f'Regiunea „{region}” e refuzată: doar „{ALLOWED_REGION}” (multi-regiunea UE).')
    for name in REGION_ENV:
        value = env.get(name, '').strip()
        if value and value != ALLOWED_REGION:
            raise SetupError(f'{name}={value}: doar „{ALLOWED_REGION}”. Șterge variabila sau pune „{ALLOWED_REGION}”.')
    return region


def check_environment(env: Mapping[str, str]) -> None:
    found = [name for name in FORBIDDEN_ENV if env.get(name, '').strip()]
    if found:
        raise SetupError(
            'Autentificarea e doar prin gcloud (Application Default Credentials). '
            f'Șterge din mediu: {", ".join(found)}.'
        )


def check_project(project: str | None) -> str:
    if not project or not _PROJECT_ID.match(project):
        raise SetupError('Dă ID-ul proiectului Google Cloud cu --project (ex. forma-vision-eval).')
    return project


def load_adc():
    """Credențialele ADC de la gcloud; refuză un cont de serviciu dintr-un fișier de chei."""
    import google.auth
    from google.auth.exceptions import DefaultCredentialsError

    try:
        credentials, _ = google.auth.default(scopes=['https://www.googleapis.com/auth/cloud-platform'])
    except DefaultCredentialsError as e:
        raise SetupError('Nu găsesc credențialele gcloud. Rulează: gcloud auth application-default login') from e
    if type(credentials).__module__.startswith('google.oauth2.service_account'):
        raise SetupError('Credențialele vin dintr-un fișier de chei de cont de serviciu: folosește gcloud.')
    return credentials


@dataclass(frozen=True)
class Reply:
    """Ce a întors modelul: textul (sau `None` la refuz), tokenii și motivul refuzului."""

    text: str | None
    input_tokens: int
    output_tokens: int
    refusal: str | None = None


class ModelClient(Protocol):
    model: str

    def classify(self, image_jpeg: bytes, user_text: str) -> Reply: ...


class ClaudeVertexClient:
    def __init__(self, model: str, project: str, region: str, credentials, effort: str):
        from anthropic import AnthropicVertex

        self.model = model
        self._effort = effort
        self._client = AnthropicVertex(project_id=project, region=region, credentials=credentials)

    def classify(self, image_jpeg: bytes, user_text: str) -> Reply:
        response = self._client.messages.create(
            model=self.model,
            max_tokens=MAX_OUTPUT_TOKENS,
            system=SYSTEM_PROMPT,
            messages=[{
                'role': 'user',
                'content': [
                    {
                        'type': 'image',
                        'source': {
                            'type': 'base64',
                            'media_type': 'image/jpeg',
                            'data': base64.standard_b64encode(image_jpeg).decode('ascii'),
                        },
                    },
                    {'type': 'text', 'text': user_text},
                ],
            }],
            output_config={'effort': self._effort, 'format': {'type': 'json_schema', 'schema': SCHEMA}},
        )
        usage = response.usage
        if response.stop_reason == 'refusal':
            details = getattr(response, 'stop_details', None)
            category = getattr(details, 'category', None) if details else None
            return Reply(None, usage.input_tokens, usage.output_tokens, refusal=f'refuz ({category or "fără categorie"})')
        text = next((block.text for block in response.content if block.type == 'text'), None)
        return Reply(text, usage.input_tokens, usage.output_tokens)


class GeminiVertexClient:
    def __init__(self, model: str, project: str, region: str, credentials, effort: str):
        from google import genai

        self.model = model
        self._effort = effort
        self._client = genai.Client(vertexai=True, project=project, location=region, credentials=credentials)

    def classify(self, image_jpeg: bytes, user_text: str) -> Reply:
        from google.genai import types

        response = self._client.models.generate_content(
            model=self.model,
            contents=[types.Part.from_bytes(data=image_jpeg, mime_type='image/jpeg'), user_text],
            config=types.GenerateContentConfig(
                system_instruction=SYSTEM_PROMPT,
                response_mime_type='application/json',
                response_json_schema=SCHEMA,
                thinking_config=types.ThinkingConfig(thinking_level=self._effort.upper()),
                max_output_tokens=MAX_OUTPUT_TOKENS,
            ),
        )
        usage = response.usage_metadata
        input_tokens = (usage.prompt_token_count or 0) if usage else 0
        output_tokens = ((usage.candidates_token_count or 0) + (usage.thoughts_token_count or 0)) if usage else 0
        text = response.text
        if text is None:
            reason = None
            if response.candidates:
                reason = response.candidates[0].finish_reason
            elif response.prompt_feedback:
                reason = response.prompt_feedback.block_reason
            return Reply(None, input_tokens, output_tokens, refusal=f'blocat ({reason or "fără motiv"})')
        return Reply(text, input_tokens, output_tokens)


def build_clients(names: list[str], project: str, region: str, effort: str,
                  env: Mapping[str, str] = os.environ) -> list[ModelClient]:
    check_environment(env)
    check_region(region, env)
    check_project(project)
    if effort not in EFFORTS:
        raise SetupError(f'Efort necunoscut „{effort}”: {", ".join(EFFORTS)}.')
    credentials = load_adc()
    clients: list[ModelClient] = []
    for name in names:
        model = MODELS[name]
        if name == 'gemini':
            clients.append(GeminiVertexClient(model, project, region, credentials, effort))
        else:
            clients.append(ClaudeVertexClient(model, project, region, credentials, effort))
    return clients
