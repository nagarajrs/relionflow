from pathlib import Path


def generate_slurm_script(
    job_name: str,
    command: str,
    gpus: int,
    memory: int,
    container_image: str,
    output_dir: Path,
) -> Path:

    script_content = f"""#!/bin/bash
#SBATCH --job-name={job_name}
#SBATCH --gres=gpu:{gpus}
#SBATCH --mem={memory}G
#SBATCH --output={output_dir}/%x_%j.out

module load singularity

singularity exec {container_image} \\
    {command}
"""

    script_path = output_dir / f"{job_name}.sbatch"
    script_path.write_text(script_content)
    return script_path
