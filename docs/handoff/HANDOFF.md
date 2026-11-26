# Handoff — 2026-11-27

**Current checkpoint:** CP0 (repo and tooling ready); only the GCP budget alerts remain. CP work paused by the user.
**Spend to date:** $0.00

## State
- Env: `.py311/` (conda, Python 3.11.18) → `.venv/` via `make setup`; CPU torch 2.15.0, MLflow 3.18.0;
  pinned in `requirements.lock` (macOS).
- `make test` (2 passed), `make lint` (ruff + mypy) green. Pre-commit hooks installed.
- DVC initialised; default remote `localstore` → `~/.ucm-dvc-store`, set in untracked `.dvc/config.local`.
- MLflow: `sqlite:///mlflow.db`, exported by the Makefile; smoke run `cp0-smoke` recorded.
- `dvc.yaml` has ingest → validate → train → eval (stubs). ADR-001 and ADR-002 accepted.
- Technical documentation: `docs/technical/`, `make docs` → `docs/technical/build/main.pdf` (22 pp,
  0 errors). Chapters 1–3, 11 (cost) and Appendix A written; 4–10 and 12 are placeholders. Five TikZ
  figures: timeline, pipeline, city split, local dev, CI.
- CP1: report date 2026-11-26; repo URL and reviewer dropped (change log).
- Pushed to public repo https://github.com/vincentondeng/urban-change-mlops; `ci` green on `main`.
- Technical doc redesigned: theme in `preamble.tex`, Sentinel-2 Nairobi cover (`cover.tex`,
  `scripts/make_cover_image.py`, scene S2B_37MBU_20240914).

## Next steps
1. CP0: Google Cloud project + budget alerts $10/25/50/100 before anything billable (user does this in
   the console; `gcloud` isn't installed).
2. Then tick CP0 in `CHECKPOINTS.md`, set `\cpdone{0}` (already filled), bump the doc to v0.2.
3. CP1: stakeholder confirmation of the section-3 targets.
4. CP2: start the Kigali fixture: `ucm.ingest` STAC search + windowed reads for 2018 and 2023.

## Open questions for the user
- Who is the stakeholder confirming the targets for CP1?

## Gotchas
- TikZ `\foreach` lists: wrap labels containing commas in braces.
- `\code{}` uses `\detokenize`, so write `~` paths with `\texttt{\textasciitilde/...}`.
- The PyTorch CPU index must be installed *before* `pip install -e .`, or pip pulls CUDA wheels on Linux.
- LaTeX build files (`*.aux`, `*.log`, `docs/technical/main.pdf`) are git-ignored; the user also builds in an editor.
- `gh` installed and logged in; `gcloud` and `terraform` aren't installed.
- CI warns that `actions/checkout@v4` and `setup-python@v5` run on deprecated Node 20; bump the versions when convenient.
