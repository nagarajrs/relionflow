import subprocess
from pathlib import Path
from core.config import get_settings


class SlurmAdapter:

    def __init__(self) -> None:
        self.settings = get_settings()

    def _bin(self, cmd: str) -> str:
        return str(Path(self.settings.SLURM_BIN_PATH) / cmd)

    def submit_job(self, script_path: str) -> str:
        result = subprocess.run(
            [self._bin("sbatch"), script_path],
            capture_output=True,
            text=True,
            check=True,
        )
        return result.stdout.strip().split()[-1]

    def get_job_status(self, job_id: str) -> str:
        result = subprocess.run(
            [self._bin("squeue"), "-j", job_id, "-h", "-o", "%T"],
            capture_output=True,
            text=True,
        )
        return result.stdout.strip() or "COMPLETED"

    def cancel_job(self, job_id: str) -> None:
        subprocess.run(
            [self._bin("scancel"), job_id],
            check=True,
        )
