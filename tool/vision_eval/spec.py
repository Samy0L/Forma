"""Sursa unică pentru tipuri, prompt și regulile răspunsului.

Fișierul e `supabase/functions/_shared/equipment_recognition.json`, citit și de funcția
`recognize-equipment`. Aici nu se scrie niciun text de prompt: orice schimbare se face în JSON,
ca măsurătoarea și aplicația să trimită exact aceleași cuvinte.
"""

from __future__ import annotations

import json
from pathlib import Path

SHARED_DIR = Path(__file__).resolve().parents[2] / 'supabase' / 'functions' / '_shared'
SPEC_FILE = SHARED_DIR / 'equipment_recognition.json'
CASES_FILE = SHARED_DIR / 'equipment_recognition_cases.json'

SPEC: dict = json.loads(SPEC_FILE.read_text(encoding='utf-8'))
