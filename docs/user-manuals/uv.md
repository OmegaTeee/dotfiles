# uv quick guide

Use one project-local `.venv` per independent project. Track `pyproject.toml` and `uv.lock`, and track `.python-version` if the team agrees on an interpreter version. Ignore `.venv/`. uv can share its download cache and managed Python installations across these isolated environments.

## Command cheatsheet

Run project commands from the project root.

| Task                                                | Command                                                             |
| --------------------------------------------------- | ------------------------------------------------------------------- |
| Start a new project                                 | `uv init`                                                           |
| Choose the project's Python                         | `uv python pin 3.12`                                                |
| Install a dependency                                | `uv add httpx`                                                      |
| Add project-specific dev tools                      | `uv add --dev pytest ruff`                                          |
| Remove a dependency                                 | `uv remove httpx`                                                   |
| Sync an existing project from its current lockfile  | `uv sync --locked`                                                  |
| Run tests using the locked project environment      | `uv run --locked pytest`                                            |
| Update one dependency intentionally                 | `uv lock --upgrade-package httpx`, then `uv sync --locked` and test |
| Check package metadata for a specific existing venv | `uv pip check --python .venv/bin/python`                            |
| Run a standalone CLI once                           | `uvx ruff check .`                                                  |
| Install a CLI for regular use across directories    | `uv tool install ruff`                                              |
| Inspect, upgrade, or remove installed CLIs          | `uv tool list`, `uv tool upgrade ruff`, `uv tool uninstall ruff`    |

## Which environment to use

| Environment                  | When it fits                                                                                                                                                                                                |
| ---------------------------- | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Project-local `.venv`        | Default for apps, libraries, notebooks tied to a project, and tools whose versions must match CI. Put test and lint tools in dev dependencies when their versions affect the project.                       |
| Shared workspace environment | Related packages in one monorepo that should resolve dependencies together and are tested as a unit. Use a uv workspace with a shared lockfile.                                                             |
| Named shared sandbox         | Short-lived experiments with a compatible stack, such as exploratory MLX notebooks. Give the sandbox a dedicated directory and its own manifest. Promote durable work into a project with its own lockfile. |
| `uvx` or `uv tool run`       | Standalone Python CLI you want to try or run occasionally. It runs in an isolated tool environment. Use the project's copy when results must match CI.                                                      |
| `uv tool install`            | Standalone CLI you want on PATH across projects. Its dependencies stay in a dedicated tool environment. Use a standalone tool only when it can operate without importing the project's own environment.     |

## Guardrails

- Use `uv add` and `uv remove` for tracked dependencies. Reserve `uv pip` for deliberately unmanaged environments or diagnostics.
- Keep `UV_PROJECT_ENVIRONMENT` scoped to individual projects when needed. A global shared path lets one project's sync overwrite another project's packages.
- Use `uv sync --locked` in CI. It fails if the lockfile needs updating and removes extraneous packages by default. Review `uv.lock` changes and run tests after upgrades.
- Avoid activating a home-level `~/.venv` in shell startup. Use `uv run` from the project root to select the intended environment.
- Keep app data, secrets, and models outside virtual environments. Confirm what an old environment holds before rebuilding it. Virtual environments can contain absolute paths in launchers, so recreate a moved environment from its manifest before relying on it.

See Astral's [project guide](https://docs.astral.sh/uv/guides/projects/), [sync and lockfile reference](https://docs.astral.sh/uv/concepts/projects/sync/), and [tool guide](https://docs.astral.sh/uv/guides/tools/).

- [x] checked
- [ ] check
