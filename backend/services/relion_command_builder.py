def build_relion_command(
    node_type: str,
    parameters: dict,
) -> str:

    base_cmd = f"relion_{node_type}"
    param_str = " ".join(
        [f"--{k} {v}" for k, v in parameters.items()]
    )
    return f"{base_cmd} {param_str}"
