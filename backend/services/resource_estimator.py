from dataclasses import dataclass


@dataclass
class ResourceRecommendation:
    recommended_gpus: int
    memory_gb: int
    estimated_runtime_hours: float


class ResourceEstimator:

    def estimate(
        self,
        particle_count: int,
        box_size: int,
        job_type: str,
        gpu_type: str,
    ) -> ResourceRecommendation:

        complexity = particle_count * (box_size ** 2)

        if job_type == "3d_refine":
            gpus = 4 if complexity > 5e10 else 2
            mem = 256 if complexity > 5e10 else 128
        elif job_type == "2d_classification":
            gpus = 2
            mem = 128
        else:
            gpus = 1
            mem = 64

        runtime = complexity / 1e10

        return ResourceRecommendation(
            recommended_gpus=gpus,
            memory_gb=mem,
            estimated_runtime_hours=round(runtime, 2),
        )
