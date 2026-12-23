"""Măsurătoarea recunoașterii aparatelor pe poze reale (Etapa 7, pasul 7A).

Compară, pe aceleași poze și cu același prompt, Claude Haiku 5.5, Claude Sonnet 5.6 și Gemini 3.8 Flash,
toate pe Vertex AI, endpoint-ul multi-regiune „eu”. Pașii de pregătire sunt în README.md.

    python tool/vision_eval/run_eval.py D:\\poze-aparate --project forma-vision-eval --dry-run
    python tool/vision_eval/run_eval.py D:\\poze-aparate --project forma-vision-eval
"""

from __future__ import annotations

import argparse
import json
import os
import sys
from collections import Counter
from datetime import datetime
from pathlib import Path

from clients import ALLOWED_REGION, EFFORTS, MODELS, SetupError, build_clients, check_region
from dataset import (
    LABELS_FILE, PREVIOUS_LABELS_FILE, DatasetError, ensure_outside_repo, labels_from_folders, load_dataset,
)
from evaluation import evaluate, summarize
from images import prepare_image
from pricing import estimate_usd
from report import render_report


def parse_args(argv: list[str]) -> argparse.Namespace:
    parser = argparse.ArgumentParser(description='Măsoară recunoașterea aparatelor pe poze reale (Vertex AI, UE).')
    parser.add_argument('folder', type=Path,
                        help='folderul cu poze (în afara repo-ului): <profil>/<tip>/poze sau poze + etichete.csv')
    parser.add_argument('--project', default=os.environ.get('GOOGLE_CLOUD_PROJECT'),
                        help='ID-ul proiectului Google Cloud (sau GOOGLE_CLOUD_PROJECT)')
    parser.add_argument('--region', default=ALLOWED_REGION, help='doar „eu”; orice altceva e refuzat')
    parser.add_argument('--models', default=','.join(MODELS), help=f'din: {", ".join(MODELS)} (separate prin virgulă)')
    parser.add_argument('--effort', default='low', choices=EFFORTS, help='efortul / nivelul de gândire, la toate modelele')
    parser.add_argument('--limit', type=int, help='doar primele N poze (pentru o probă)')
    parser.add_argument('--out', type=Path, help='unde se scriu raportul și rezultatele (implicit: folderul cu poze)')
    parser.add_argument('--dry-run', action='store_true', help='verifică pozele și etichetele, fără niciun apel')
    parser.add_argument('--yes', action='store_true', help='nu mai cere confirmare înainte de apeluri')
    return parser.parse_args(argv)


def model_names(text: str) -> list[str]:
    names = [n.strip() for n in text.split(',') if n.strip()]
    unknown = [n for n in names if n not in MODELS]
    if unknown or not names:
        raise SetupError(f'Modele necunoscute: {", ".join(unknown) or "(niciunul)"}. Alege din: {", ".join(MODELS)}.')
    return list(dict.fromkeys(names))


def main(argv: list[str] | None = None) -> int:
    if hasattr(sys.stdout, 'reconfigure'):
        sys.stdout.reconfigure(encoding='utf-8')
        sys.stderr.reconfigure(encoding='utf-8')
    args = parse_args(sys.argv[1:] if argv is None else argv)
    try:
        region = check_region(args.region, os.environ)
        names = model_names(args.models)
        generated = labels_from_folders(args.folder)
        if generated is not None:
            if generated.previous is not None:
                print(f'{LABELS_FILE} era diferit de foldere: l-am mutat în {PREVIOUS_LABELS_FILE}.')
            state = 'am scris' if generated.written else 'neschimbat,'
            print(f'Etichetele din foldere: {state} {LABELS_FILE} ({generated.rows} poze).')
        samples = load_dataset(args.folder)
        if args.limit:
            samples = samples[: args.limit]
        out_dir = (args.out or args.folder).resolve()
        ensure_outside_repo(out_dir, 'Dosarul pentru rezultate')
        out_dir.mkdir(parents=True, exist_ok=True)
    except (SetupError, DatasetError) as e:
        print(f'Oprit: {e}', file=sys.stderr)
        return 2

    print(f'{len(samples)} poze; pregătesc fiecare poză (1024 px, fără EXIF)…')
    prepared = []
    problems = []
    for sample in samples:
        try:
            prepared.append((sample, prepare_image(sample.path)))
        except Exception as e:  # noqa: BLE001 - orice poză care nu se deschide e raportată
            problems.append(f'{sample.file}: {type(e).__name__}: {e}')
    if problems:
        print('Oprit: unele poze nu se pot deschide:\n- ' + '\n- '.join(problems), file=sys.stderr)
        return 2

    calls = len(prepared) * len(names)
    estimate = sum(estimate_usd(MODELS[n], len(prepared)) for n in names)
    print(f'Modele: {", ".join(MODELS[n] for n in names)}; regiunea „{region}”; efort {args.effort}.')
    print(f'Apeluri: {calls}. Cost estimat (ordin de mărime): ~${estimate:.2f}.')
    if args.dry_run:
        print('Verificare fără apeluri: pozele și etichetele sunt în regulă.')
        return 0

    try:
        clients = build_clients(names, args.project, region, args.effort)
    except SetupError as e:
        print(f'Oprit: {e}', file=sys.stderr)
        return 2
    if not args.yes:
        reply = input('Continui? [d/N] ').strip().lower()
        if reply not in ('d', 'da', 'y', 'yes'):
            print('N-am trimis nimic.')
            return 1

    def progress(index: int, sample) -> None:
        print(f'  {index}/{len(prepared)}  {sample.file}', flush=True)

    results, interrupted = evaluate(prepared, clients, on_progress=progress)

    stamp = datetime.now().strftime('%Y%m%d-%H%M%S')
    results_path = out_dir / f'rezultate-{stamp}.jsonl'
    report_path = out_dir / f'raport-{stamp}.md'
    with results_path.open('w', encoding='utf-8', newline='\n') as f:
        for r in results:
            f.write(json.dumps(r.to_json(), ensure_ascii=False) + '\n')
    done = {r.file for r in results}
    stats = [summarize(results, MODELS[n]) for n in names]
    report = render_report(
        stats,
        when=datetime.now().strftime('%d.%m.%Y %H:%M'),
        region=region,
        effort=args.effort,
        photos=len(done),
        profiles=Counter(s.profile for s, _ in prepared if s.file in done),
        interrupted=interrupted,
    )
    report_path.write_text(report, encoding='utf-8', newline='\n')
    print(f'Raportul: {report_path}')
    print(f'Rezultatele pe fiecare poză: {results_path}')
    return 130 if interrupted else 0


if __name__ == '__main__':
    sys.exit(main())
