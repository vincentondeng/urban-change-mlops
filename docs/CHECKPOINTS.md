# Checkpoints

Each checkpoint (CP) ends on **exit criteria** that can be checked by a command or an artifact. A CP is
done only when all of them hold; tick them here and note the evidence in the handoff.
Every CP also requires its technical-documentation chapter (`docs/technical/`, see CLAUDE.md).
Weeks follow the inception workplan (10 weeks FTE; ≈6 months at 15 h/week). Cost caps are cumulative
guides against the $100 cap; real spend goes in `cost_ledger.md`.

| CP | Name | Week | Cost cap | Payment milestone |
|----|------|------|----------|-------------------|
| 0 | Repo and tooling ready | W1 | $0 | |
| 1 | Inception accepted | W1 | $0 | 1 (20%) |
| 2 | Data ingest + validation, dataset v1 frozen | W2–3 | $1 | |
| 3 | Hand-checked labels | W3–4 | $1 | |
| 4 | Baseline + frozen evaluation protocol | W4 | $1 | |
| 5 | U-Net main model registered | W5–6 | $5 | |
| 6 | Prithvi extension + ablations | W6–7 | $30 | |
| 7 | Cross-city evaluation report | W7 | $30 | 2 (40%) with CP8 |
| 8 | Serving + CI/CD with metric gate | W8 | $35 | 2 (40%) with CP7 |
| 9 | Monitoring, drift drill, rollback | W9 | $35 | |
| 10 | Handover | W10 | $40 | 3 (40%) |

---

## CP0 — Repo and tooling ready
- [x] `make setup && make test && make lint` pass on a fresh venv.
- [x] CPU-only torch in CI and `Dockerfile.serve` (via the PyTorch CPU index); pip cache in CI.
- [x] `dvc init`; DVC remote chosen and recorded in ADR-001 (local remote is fine until CP2).
- [x] MLflow local SQLite tracking works (`mlflow ui` shows a dummy run); ADR-002 accepted.
- [x] `dvc.yaml` has the `eval` stage the appendix promises (ingest → validate → train → eval).
- [x] Technical documentation set up (`make docs`); chapters 1–3 and cost written.
- [x] Initial commit; public repo github.com/vincentondeng/urban-change-mlops; `ci.yml` green (run 45897942289, 1m28s).
- [ ] GCP project with billing **budget alerts at $10 / $25 / $50 / $100** (do this before any paid resource).

## CP1 — Inception accepted
- [x] Report date: 2026-11-26. Repo URL and reviewer dropped from the report by the user (2026-11-26).
- [ ] Stakeholder confirmed the section-3 targets (or changed them; changes logged below).
- [ ] Payment milestone 1 invoiced.

## CP2 — Data ingest + validation, dataset v1 frozen
- [ ] Fixture first: one city (Kigali, smallest AOI), both dates, end to end through `dvc repro validate`.
- [ ] `ucm.ingest`: STAC search → cloud-masked seasonal composite (<20% cloud) for 8 cities × 2 dates.
- [ ] `ucm.validation`: cloud fraction, co-registration offset, duplicate/corrupt tiles, date gaps; each
      check has a unit test with a bad-tile fixture in `tests/data/`.
- [ ] `ucm.labels`: weak change labels from Open Buildings 2.5D Temporal (2018 vs 2023); Overture cross-check.
- [ ] `dvc push` done; dataset hash in `data_card.md`; data card filled (sources, licences, gaps).

## CP3 — Hand-checked labels
- [ ] Labelling protocol written (`docs/reports/labelling_protocol.md`).
- [ ] 15 tiles × 8 cities = 120 tiles labelled and double-checked; DVC-tracked.
- [ ] Label-noise estimate (weak vs hand) per city reported.

## CP4 — Baseline + frozen evaluation protocol
- [ ] Splits frozen: spatial blocks (≈20%) per training city, LOCO folds, held-out Lusaka/Dakar;
      split file committed and its hash recorded.
- [ ] `ucm.evaluate`: F1/precision/recall/IoU (pixel + object), ECE + reliability diagram, bootstrap CIs.
- [ ] Baselines: index differencing with tuned threshold, then random forest; scores logged in MLflow.
- [ ] Small CPU **gate fixture** (a few validation tiles, a few MB) for CI, separate from the full eval.

## CP5 — U-Net main model registered
- [ ] `ucm.train` (Lightning) reads `params.yaml`, logs to MLflow; smoke train runs on CPU in CI in <5 min.
- [ ] Runs on Kaggle/Colab free GPU; mixed precision; seeds fixed.
- [ ] Best model beats baseline on validation; registered in MLflow with data hash + git SHA.

## CP6 — Prithvi extension + ablations
- [ ] Spend approved by the user before any paid GPU; L4 spot; budget per run noted in the ledger.
- [ ] Prithvi-EO-2.0 fine-tune compared with U-Net on validation and LOCO.
- [ ] Ablations: label cleaning, augmentation, bands, encoder — one table in `docs/reports/`.

## CP7 — Cross-city evaluation report
- [ ] One frozen-protocol run on Lusaka and Dakar; results with intervals vs section-3 targets.
- [ ] Error analysis by terrain, cloud, settlement type, density; failure gallery.
- [ ] `docs/reports/evaluation.md` and model card performance section filled.

## CP8 — Serving + CI/CD with metric gate
- [ ] FastAPI `/predict` with pydantic schemas and contract tests; CPU image built and scanned.
- [ ] Terraform: Cloud Run (min-instances 0), Artifact Registry with cleanup policy, GCS bucket.
- [ ] `model-gate.yml` fails on a deliberately worse model (demonstrated in a PR).
- [ ] Load test: p95 ≤ 20 s per 10×10 km tile; measured cost per 1 000 km² replaces the estimate.

## CP9 — Monitoring, drift drill, rollback
- [ ] Evidently drift report as a scheduled batch job (no always-on server).
- [ ] Simulated hazy-season composite triggers the alert; runbook steps followed.
- [ ] Rollback: previous registered model re-promoted in one command, tested.

## CP10 — Handover
- [ ] Model card, data card, runbook, all ADRs accepted, final report.
- [ ] Fresh-clone test: a new machine reaches a trained model with the documented commands.
- [ ] Idle cloud resources destroyed or scaled to zero; final spend in the ledger.

---

## Change log
| Date | Change | Reason | Agreed by |
|------|--------|--------|-----------|
| 2026-11-26 | Repo URL and reviewer fields left out of the inception report | Not needed | Author |
| 2026-11-27 | LaTeX technical documentation added as an exit criterion of every CP | Detailed record with diagrams | Author |
