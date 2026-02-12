from sqlalchemy.orm import Session
from services.resource_estimator import ResourceEstimator
from services.relion_command_builder import build_relion_command
from services.slurm_adapter import SlurmAdapter
from utils.script_generator import generate_slurm_script
from pathlib import Path


class JobService:

    def __init__(self):
        self.estimator = ResourceEstimator()
        self.scheduler = SlurmAdapter()

    def submit(
        self,
        db: Session,
        run,
    ):

        rec = self.estimator.estimate(
            run.particle_count,
            run.box_size,
            run.node_type,
            run.gpu_type,
        )

        cmd = build_relion_command(run.node_type, run.parameters)

        script_path = generate_slurm_script(
            job_name=f"relion_{run.id}",
            command=cmd,
            gpus=rec.recommended_gpus,
            memory=rec.memory_gb,
            container_image=run.container_image,
            output_dir=Path("/tmp"),
        )

        job_id = self.scheduler.submit_job(str(script_path))

        run.slurm_job_id = job_id
        run.generated_command = cmd
        run.gpu_count = rec.recommended_gpus
        run.memory_gb = rec.memory_gb

        db.commit()
