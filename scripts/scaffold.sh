#!/usr/bin/env bash
# scaffold.sh - create the urban-change-mlops repository skeleton.
# Usage: bash scaffold.sh [target-dir]      (default: urban-change-mlops)
# Safe to re-run: existing files are never overwritten.
set -euo pipefail

ROOT="${1:-urban-change-mlops}"
PKG="ucm"

mkdir -p "$ROOT"
cd "$ROOT"

# ---------- helper: write a file only if it does not exist ----------
put() {  # put <path>  (content from stdin)
  local f="$1"
  mkdir -p "$(dirname "$f")"
  if [ -e "$f" ]; then
    echo "skip   $f (exists)"
    cat >/dev/null
  else
    cat >"$f"
    echo "create $f"
  fi
}

# ---------- directories ----------
for d in \
  .github/workflows configs data/raw data/interim data/processed \
  src/$PKG/ingest src/$PKG/labels src/$PKG/validation src/$PKG/datasets \
  src/$PKG/models src/$PKG/serve src/$PKG/monitoring \
  tests/unit tests/integration tests/data tests/load \
  docker infra/terraform docs/adr docs/reports notebooks scripts; do
  mkdir -p "$d"
done

# ---------- python package stubs ----------
for m in "" ingest labels validation datasets models serve monitoring; do
  p="src/$PKG/${m:+$m/}__init__.py"
  [ -e "$p" ] || { : >"$p"; echo "create $p"; }
done
put src/$PKG/train.py <<'EOF'
"""Training entry point (PyTorch Lightning). Reads params.yaml, logs to MLflow."""


def main() -> None:
    raise NotImplementedError("Implement after the baseline and eval protocol are frozen.")


if __name__ == "__main__":
    main()
EOF
put src/$PKG/evaluate.py <<'EOF'
"""Frozen evaluation protocol: F1/IoU/precision/recall + calibration (ECE).

Splits and metrics are defined once and must not change after tuning begins.
"""


def main() -> None:
    raise NotImplementedError


if __name__ == "__main__":
    main()
EOF
put src/$PKG/serve/app.py <<'EOF'
"""FastAPI inference service."""
from fastapi import FastAPI

app = FastAPI(title="urban-change-mlops")


@app.get("/healthz")
def healthz() -> dict:
    return {"status": "ok"}
EOF
put tests/unit/test_smoke.py <<'EOF'
def test_import():
    import ucm  # noqa: F401
EOF

# ---------- project files ----------
put README.md <<'EOF'
# urban-change-mlops

Urban change detection from Sentinel-2 imagery, built as a production ML system:
versioned data, tracked experiments, honest cross-city evaluation, CI/CD with a
metric gate, containerized serving, drift monitoring and a documented handover.

## Quickstart
```bash
make setup     # create env, install, pre-commit
make data      # dvc pull / ingest
make train     # train and log to MLflow
make eval      # frozen evaluation protocol
make serve     # run the API locally
make test
```

## Documentation
- `docs/inception_report.tex` - scope, success criteria, workplan
- `docs/adr/` - architecture decision records
- `docs/model_card.md`, `docs/data_card.md`, `docs/runbook.md`

## Status
Draft. See the inception report for targets and milestones.
EOF

put pyproject.toml <<'EOF'
[build-system]
requires = ["setuptools>=68"]
build-backend = "setuptools.build_meta"

[project]
name = "ucm"
version = "0.1.0"
description = "Urban change detection MLOps"
requires-python = ">=3.10"
dependencies = [
  "numpy", "pandas", "rasterio", "pystac-client", "torch", "pytorch-lightning",
  "mlflow", "dvc", "fastapi", "uvicorn", "pydantic", "pyyaml", "evidently",
]

[project.optional-dependencies]
dev = ["pytest", "ruff", "mypy", "pre-commit"]

[tool.setuptools.packages.find]
where = ["src"]

[tool.ruff]
line-length = 100

[tool.pytest.ini_options]
testpaths = ["tests"]
EOF

put Makefile <<'EOF'
.PHONY: setup data train eval serve test lint
setup:
	python -m venv .venv && . .venv/bin/activate && pip install -e ".[dev]" && pre-commit install
data:
	dvc repro ingest validate
train:
	dvc repro train
eval:
	python -m ucm.evaluate
serve:
	uvicorn ucm.serve.app:app --reload
test:
	pytest -q
lint:
	ruff check src tests
EOF

put params.yaml <<'EOF'
data:
  cities_train: []        # fill in
  cities_test: []         # held-out, never used for tuning
  tile_size: 256
  date_pairs: []
model:
  name: unet
  encoder: resnet34
train:
  seed: 42
  epochs: 30
  batch_size: 16
  lr: 0.0003
eval:
  threshold: 0.5
  bootstrap_samples: 1000
EOF

put dvc.yaml <<'EOF'
# Pipeline skeleton. Replace "cmd" lines as modules are implemented.
stages:
  ingest:
    cmd: python -m ucm.ingest.run
    deps: [src/ucm/ingest]
    params: [data]
    outs: [data/raw]
  validate:
    cmd: python -m ucm.validation.run
    deps: [data/raw, src/ucm/validation]
    outs: [data/interim]
  train:
    cmd: python -m ucm.train
    deps: [data/interim, src/ucm/train.py]
    params: [model, train]
EOF

put .gitignore <<'EOF'
.venv/
__pycache__/
*.pyc
.ipynb_checkpoints/
mlruns/
/data/raw
/data/interim
/data/processed
*.tfstate*
.terraform/
.env
EOF

put configs/README.md <<'EOF'
Data, model and evaluation configs (YAML) live here.
EOF

# ---------- docker ----------
put docker/Dockerfile.serve <<'EOF'
FROM python:3.11-slim
WORKDIR /app
COPY pyproject.toml .
COPY src ./src
RUN pip install --no-cache-dir -e .
EXPOSE 8080
CMD ["uvicorn", "ucm.serve.app:app", "--host", "0.0.0.0", "--port", "8080"]
EOF
put docker/Dockerfile.train <<'EOF'
FROM pytorch/pytorch:2.3.0-cuda12.1-cudnn8-runtime
WORKDIR /app
COPY pyproject.toml .
COPY src ./src
RUN pip install --no-cache-dir -e .
CMD ["python", "-m", "ucm.train"]
EOF

# ---------- CI ----------
put .github/workflows/ci.yml <<'EOF'
name: ci
on:
  pull_request:
  push:
    branches: [main]
jobs:
  test:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: actions/setup-python@v5
        with:
          python-version: "3.11"
      - run: pip install -e ".[dev]"
      - run: ruff check src tests
      - run: pytest -q
EOF
put .github/workflows/model-gate.yml <<'EOF'
name: model-gate
# Runs the frozen evaluation and FAILS if metrics regress beyond tolerance.
on:
  workflow_dispatch:
  pull_request:
    paths: ["src/ucm/models/**", "src/ucm/train.py", "params.yaml"]
jobs:
  gate:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: actions/setup-python@v5
        with:
          python-version: "3.11"
      - run: pip install -e ".[dev]"
      - run: echo "TODO - dvc pull, run python -m ucm.evaluate, compare against baseline metrics, exit 1 on regression"
EOF
put .github/workflows/release.yml <<'EOF'
name: release
on:
  push:
    tags: ["v*"]
jobs:
  build-deploy:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - run: docker build -f docker/Dockerfile.serve -t urban-change-mlops:${{ github.ref_name }} .
      - run: echo "TODO - scan image, push, deploy to staging, run load/contract tests, canary promote"
EOF

# ---------- infra ----------
put infra/terraform/main.tf <<'EOF'
# Cloud resources as code. Fill in provider and resources (see ADR-005, ADR-006).
terraform {
  required_version = ">= 1.6"
}
EOF

# ---------- docs ----------
put docs/adr/ADR-000-template.md <<'EOF'
# ADR-000: <title>

- Status: Proposed | Accepted | Superseded by ADR-xxx
- Date: YYYY-MM-DD

## Context
What problem or constraint forces a decision?

## Options considered
1. Option A - pros / cons
2. Option B - pros / cons

## Decision
What was chosen, and why (include cost, latency, accuracy or effort numbers where possible).

## Consequences
What becomes easier or harder; what to revisit and when.
EOF
for n in 001:data-versioning 002:experiment-tracking 003:training-framework \
         004:serving-framework 005:hosting 006:infrastructure-as-code \
         007:ci-cd 008:monitoring; do
  id="${n%%:*}"; slug="${n#*:}"
  put "docs/adr/ADR-${id}-${slug}.md" <<EOF
# ADR-${id}: ${slug//-/ }

- Status: Proposed
- Date: YYYY-MM-DD

## Context

## Options considered

## Decision

## Consequences
EOF
done

put docs/model_card.md <<'EOF'
# Model card
- **Intended use / users:**
- **Out-of-scope uses:**
- **Training data (see data card):**
- **Evaluation protocol and results (held-out cities, with intervals):**
- **Performance by context (terrain, cloud cover, density):**
- **Calibration:**
- **Known failure modes and limits:**
- **Ethical considerations:**
- **Version, date, contact:**
EOF
put docs/data_card.md <<'EOF'
# Data card
- **Sources and licences:**
- **Cities and date ranges:**
- **Label construction and estimated noise:**
- **Splits (frozen):**
- **Known gaps and biases:**
- **Version / DVC hash:**
EOF
put docs/runbook.md <<'EOF'
# Runbook
## Deploy
## Roll back (re-promote previous registered model)
## Alerts and what to do
| Alert | Likely cause | First action |
|-------|--------------|--------------|
## Retraining procedure
## Contacts
EOF
put docs/reports/.gitkeep </dev/null
put notebooks/.gitkeep </dev/null
put scripts/.gitkeep </dev/null
for d in data/raw data/interim data/processed tests/integration tests/data tests/load; do
  [ -e "$d/.gitkeep" ] || : >"$d/.gitkeep"
done

echo
echo "Done. Next steps:"
echo "  cd $ROOT && git init && dvc init && make setup"
echo "  Copy inception_report_template.tex to docs/inception_report.tex and fill in the amber fields."
