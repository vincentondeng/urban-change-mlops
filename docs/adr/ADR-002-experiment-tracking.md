# ADR-002: experiment tracking and registry

- Status: Accepted
- Date: 2026-11-27

## Context
Every run must be traceable to code (git SHA), data (DVC hash) and parameters, and approved models need
a registry with stages so they can be promoted or rolled back (CP5, CP9). Hosted tracking would add a
monthly cost or a dependency on a free tier.

## Options considered
1. **MLflow, local SQLite backend + local artifact store**: free, model registry included, no server.
2. MLflow on a hosted server (Cloud Run + Cloud SQL): shared access, but Cloud SQL costs ≈$7+/month
   even when idle.
3. Weights & Biases: excellent UI and free personal tier, but hosted elsewhere and no self-hosted registry.

## Decision
MLflow with `MLFLOW_TRACKING_URI=sqlite:///mlflow.db` (exported by the Makefile) and artifacts in
`./mlartifacts`, both git-ignored. `make mlflow-ui` browses runs locally. Kaggle/Colab runs log to a
SQLite file on the notebook and the file is copied back, or they log their metrics in a JSON file that
is imported afterwards.

## Consequences
- Zero cost; registry available from day one.
- Tracking data lives on one machine. Before CP8, push the registered model's artifacts to the GCS
  bucket so CI and Cloud Run can pull them.
- Revisit if a second person needs live access (switch to a hosted MLflow with a GCS artifact store).
