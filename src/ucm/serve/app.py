"""FastAPI inference service."""
from fastapi import FastAPI

app = FastAPI(title="urban-change-mlops")


@app.get("/healthz")
def healthz() -> dict:
    return {"status": "ok"}
