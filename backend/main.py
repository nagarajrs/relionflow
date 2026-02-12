from fastapi import FastAPI
from core.logging import setup_logging, CorrelationFilter
from core.middleware import CorrelationIdMiddleware
import logging

setup_logging()

app = FastAPI(title="RelionFlow")

app.add_middleware(CorrelationIdMiddleware)

@app.get("/health")
def health():
    return {"status": "ok"}
