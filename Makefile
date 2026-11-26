.PHONY: setup data train eval serve test lint mlflow-ui docs

# Base interpreter for the venv. Locally: .py311 (conda, Python 3.11) to match CI and Docker.
PYTHON ?= $(if $(wildcard .py311/bin/python),.py311/bin/python,python3)
VENV := .venv
BIN := $(VENV)/bin
# CPU-only torch keeps installs small and fast (CUDA wheels are only needed on GPU training hosts).
TORCH_INDEX := https://download.pytorch.org/whl/cpu

# Local experiment tracking: SQLite backend + ./mlartifacts, no server (ADR-002).
export MLFLOW_TRACKING_URI ?= sqlite:///mlflow.db

setup:
	$(PYTHON) -m venv $(VENV)
	$(BIN)/pip install -q --upgrade pip
	$(BIN)/pip install -q torch --index-url $(TORCH_INDEX)
	$(BIN)/pip install -q -e ".[dev]"
	$(BIN)/pre-commit install
data:
	$(BIN)/dvc repro validate
train:
	$(BIN)/dvc repro train
eval:
	$(BIN)/dvc repro eval
serve:
	$(BIN)/uvicorn ucm.serve.app:app --reload
test:
	$(BIN)/pytest -q
lint:
	$(BIN)/ruff check src tests
	$(BIN)/mypy src
mlflow-ui:
	$(BIN)/mlflow ui --backend-store-uri $(MLFLOW_TRACKING_URI)
docs:
	cd docs/technical && latexmk -pdf -interaction=nonstopmode -halt-on-error -outdir=build main.tex
