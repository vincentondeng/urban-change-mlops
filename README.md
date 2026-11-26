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
- `docs/inception_report_v0.1.pdf` - scope, success criteria, workplan
- `docs/technical/` - technical documentation (LaTeX, `make docs`), updated every checkpoint
- `docs/CHECKPOINTS.md` - checkpoint plan and exit criteria
- `docs/adr/` - architecture decision records
- `docs/model_card.md`, `docs/data_card.md`, `docs/runbook.md`

## Status
Draft. See the inception report for targets and milestones.
