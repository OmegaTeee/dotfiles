# Home folder audit

Audited **December 1, 2026**, following the initial inventory of 148 top-level hidden directories. The checks covered the dotfiles repo, selected live configuration and launchers, and a snapshot of running process executable paths. An absent reference or an old directory timestamp is only a clue. Apps can use paths outside the areas checked.

## Shell and toolchains

| Path                                                                | Finding and disposition                                                                                                                                                 |
| ------------------------------------------------------------------- | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `~/.config/zsh`, `~/.local/bin`, `~/.local/share`, `~/.local/state` | Current config, user commands, data, and state. Node resolves from mise under `~/.local/share`.                                                                         |
| `~/.nodenv`                                                         | Archived to `~/.local/state/dotfiles/archive/nodenv-2026-12-01`. All 33 version entries were dangling symlinks. About 8 KB.                                             |
| `~/.rbenv`                                                          | Keep. `~/.local/bin/ruby` links directly to Ruby 3.2.8 inside this directory.                                                                                           |
| `~/.zfunc`                                                          | Keep. Zsh adds it to its completion path and it contains `_comfy`.                                                                                                      |
| `~/.zsh_sessions`                                                   | Possible old history. Apple Terminal uses `${ZDOTDIR:-$HOME}/.zsh_sessions`, and a newer directory exists under `~/.config/zsh`. Keep until session history is checked. |
| `~/.zsh_backup`                                                     | Old configs and history, plus a file named `tokens`. Treat as sensitive and review privately.                                                                           |
| `~/.colima`, `~/.bun`, `~/.cargo`, `~/.rustup`                      | Keep. Colima stores VM state here, and Bun and Rust use the installed home toolchains.                                                                                  |
| `~/.ssh`, `~/.gnupg`, `~/.kube`                                     | Leave outside this cleanup. They may contain credentials or connection settings.                                                                                        |

The nodenv move is reversible if the original path is vacant.

```zsh
if [[ ! -e "$HOME/.nodenv" && ! -L "$HOME/.nodenv" ]]; then
  mv -n "$HOME/.local/state/dotfiles/archive/nodenv-2026-12-01" "$HOME/.nodenv"
fi
```

## Python environments

| Environment          | Evidence                                                                                                                                                                                                                                                         | Disposition                                                                                                                                                                                          |
| -------------------- | ---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | ---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `~/.venv`            | About 537 MB at initial inventory. Created with uv and uses uv-managed Python 3.12.11. Contains MLX, MLX-LM, MLX Optiq, pytest, and Ruff. `uv pip check` found 101 packages with compatible declared dependencies.                                               | Archived to `~/.local/state/dotfiles/archive/venv-2026-12-01` after the owner confirmed it was unused. Restore it to its original path before using its launchers, which may contain absolute paths. |
| `~/.open-webui-venv` | About 2.4 GB. Contains Open WebUI 0.8.10 and uses uv-managed Python 3.11.14. `uv pip check` found 20 declared dependency mismatches across 283 packages, including aiohttp and ChromaDB. The directory also contains a secret-key file and a `models` directory. | Keep for local Open WebUI use. Identify and back up any application data, secret, and model references before rebuilding in a fresh environment.                                                     |

Neither environment appeared in the initial process snapshot, and no listener was found on TCP 8080. The targeted launcher and configuration search found no references establishing a consumer. Secret values were not read during the audit.

Open WebUI later returned HTTP 200 from `/health` in a localhost smoke test using temporary data and offline settings. Model inference and login were outside the test. Startup can take more than 20 seconds.

For a new local session with persistent app data, run the following. Starting in the environment directory lets the CLI find the existing key file.

```zsh
(
  umask 077
  webui_data="${XDG_DATA_HOME:-$HOME/.local/share}/open-webui"
  mkdir -p "$webui_data" && cd "$HOME/.open-webui-venv" || exit 1
  DATA_DIR="$webui_data" ./bin/open-webui serve --host 127.0.0.1 --port 8080
)
```

Open `http://127.0.0.1:8080` once startup finishes. Use Ctrl-C to stop the server.

For new Python work, see the [uv quick guide](user-manuals/uv.md).
