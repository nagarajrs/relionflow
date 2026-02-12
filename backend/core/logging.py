import logging
import sys
import uuid
from contextvars import ContextVar

correlation_id: ContextVar[str] = ContextVar("correlation_id", default=None)


def setup_logging() -> None:
    logging.basicConfig(
        level=logging.INFO,
        format="%(asctime)s %(levelname)s [%(correlation_id)s] %(name)s - %(message)s",
        handlers=[logging.StreamHandler(sys.stdout)],
    )


class CorrelationFilter(logging.Filter):
    def filter(self, record):
        record.correlation_id = correlation_id.get() or "-"
        return True


def generate_correlation_id() -> str:
    return str(uuid.uuid4())
