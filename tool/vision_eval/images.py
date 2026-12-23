"""Poza se pregătește ca în aplicație: orientarea din EXIF aplicată, latura lungă de cel mult
1024 px, JPEG fără EXIF (deci fără GPS, dată sau modelul telefonului)."""

from __future__ import annotations

import io
from pathlib import Path

MAX_SIDE = 1024
JPEG_QUALITY = 85


def prepare_image(path: Path) -> bytes:
    from PIL import Image, ImageOps

    with Image.open(path) as source:
        image = ImageOps.exif_transpose(source)
        image = image.convert('RGB')
        image.thumbnail((MAX_SIDE, MAX_SIDE), Image.Resampling.LANCZOS)
        out = io.BytesIO()
        # Fără `exif=`: Pillow nu copiază metadatele într-un JPEG nou.
        image.save(out, format='JPEG', quality=JPEG_QUALITY, optimize=True)
        return out.getvalue()
