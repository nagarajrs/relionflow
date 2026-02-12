from pydantic_settings import BaseSettings
from pydantic import Field
from functools import lru_cache


class Settings(BaseSettings):
    DATABASE_URL: str
    SECRET_KEY: str
    SLURM_BIN_PATH: str = "/usr/bin"
    DEFAULT_CONTAINER_IMAGE: str = "relion:4.0"
    SCHEDULER_TYPE: str = "slurm"

    class Config:
        env_file = ".env"


@lru_cache
def get_settings() -> Settings:
    return Settings()