# Colima Docker

This guide starts with operating notes for local Colima and Docker use.

## Ownership boundary

| Area               | Owner                                                                                                    |
| ------------------ | -------------------------------------------------------------------------------------------------------- |
| macOS host         | Colima, Docker client, Docker contexts, VS Code, Keychain-backed secrets, Metal/local model servers.     |
| Colima VM          | Linux container runtime and Compose services.                                                            |
| Devcontainer       | Project runtimes, dependencies, compilers, linters, tests, and project CLIs.                             |
| Project repository | `.devcontainer/`, Dockerfile, lockfiles, `packageManager`, `pyproject.toml`, and other project metadata. |

Keep host control-plane tools on macOS. Do not copy host PATH or global CLI directories into devcontainers. Install only the tools project metadata needs.

## Shell functions

| Function        | Command              |
| --------------- | -------------------- |
| `colima-start`  | `colima start "$@"`  |
| `colima-status` | `colima status "$@"` |
| `colima-stop`   | `colima stop "$@"`   |

The wrappers intentionally pass arguments through to Colima. Use the standard Colima flags you need for CPU, memory, architecture, or runtime changes.

## Default profile

`apps.d/10-colima.zsh` sets `COLIMA_PROFILE=linux-vm`, and Colima uses it whenever no `-p`/`--profile` flag is given. So `colima-start`, `colima-status`, `colima-stop`, the auto-start hook and `colima-test` all work on `linux-vm`. Starting a profile also switches Docker's current context to it (`colima-linux-vm`).

To reach another profile, pass it explicitly (`colima-start -p default`) or override the variable for one command (`COLIMA_PROFILE=default colima-status`).

## Auto-start behavior

`config/zsh/apps.d/10-colima.zsh` can start Colima (the `linux-vm` profile) when you enter the project root. It is off by default.

```zsh
export ZSH_AUTO_START_COLIMA=1
```

`COLIMA_PROJECT_ROOT` defaults to `PROJECT_FOLDER`. Set it only if you need a different automatic boundary.

## Common checks

```zsh
colima-status
docker context show
docker ps
docker compose version
```

If Docker commands fail, check `colima-status` first. Then verify the active Docker context. Do not fix a Docker context problem by installing project tools globally on the host.

## Reinstall host tooling

If you need to reinstall or repair the host Docker and Colima setup on macOS, run:

```zsh
scripts/setup-colima-docker.sh
```

The helper installs Docker CLI tooling, configures `~/.docker/config.json`, links the Docker CLI plugins, and installs Colima. Start Colima after the script finishes if you need the VM running.

## Devcontainer guidance

Use a project-owned `.devcontainer/` directory when a repository needs a container. Put project runtimes and package-manager versions in the project.

For host services that intentionally stay on macOS, use explicit endpoints from the container:

```json
{
  "remoteEnv": {
    "OPENAI_BASE_URL": "http://host.docker.internal:8787/v1",
    "LM_STUDIO_API_URL": "http://host.docker.internal:1234/v1"
  }
}
```

Do not pass secrets through a file. Use the project-specific secret plan and keep credentials out of Git.

## Common pitfalls

- Do not install `colima` inside application containers.
- Do not bind-mount complete host PATH into a devcontainer.
- Do not rely on host global `node_modules`, Python virtual environments, or caches from a project container.
- Do not add a second lockfile to hide a missing project dependency.
- Do not move Metal/local model binaries into Linux containers. Expose the host HTTP service when a project needs them.
