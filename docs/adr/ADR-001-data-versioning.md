# ADR-001: data versioning

- Status: Accepted
- Date: 2026-11-27

## Context
Imagery composites, weak labels, hand-checked labels and checkpoints (≈20 GB in total, inception report
B.2) must be versioned alongside code so a fresh clone can reproduce the dataset. Budget cap is $100.

## Options considered
1. **DVC**: pipelines (`dvc.yaml`) plus content-addressed storage on any remote. Free, git-native.
   Con: one more CLI to learn.
2. Git LFS: simple, but GitHub's free LFS quota is 1 GB storage/bandwidth, too small; no pipelines.
3. lakeFS: powerful branching, but needs a server to run, which is overkill for one person.

## Decision
DVC, in two stages:
- **Now (CP0–CP2 fixture):** local remote `~/.ucm-dvc-store`, set in `.dvc/config.local` (untracked,
  machine-specific). Cost $0.
- **From CP2 full ingest:** a Google Cloud Storage bucket created by Terraform, set as the default
  remote in `.dvc/config`, with CI reading through a service-account secret. ≈20 GB × $0.02 =
  ≈$0.40/month.

## Consequences
- `dvc repro` / `dvc push` / `dvc pull` are the only data commands; the Makefile wraps them.
- Until the GCS remote exists, data lives on one machine: back up `~/.ucm-dvc-store` or move to GCS
  before relying on it.
- Revisit if storage grows past 50 GB.
