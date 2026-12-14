# serena-shell-adapter

Registers the external [`shell-lsp`](https://github.com/mridriven/shell-lsp)
binary with Serena (via SolidLSP's entry-point registration) as the `shell`
language server, matching `.sh`, `.bash`, and `.zsh` files.

Why: Serena's built-in `bash` server only matches `.sh`/`.bash` (no `.zsh`)
and hardcodes the npm `bash-language-server`. shell-lsp 0.5.x speaks LSP
over stdio (`shell-lsp serve`) with real zsh support.

## Install into Serena's uv-tool environment

```bash
uv pip install --python /Users/visualval/uv-tools/serena-agent/bin/python \
  /Users/visualval/workspaces/dotfiles/scripts/serena-shell-adapter
```

> **After every `uv tool upgrade serena-agent`, re-run this install** —
> upgrading the tool recreates its venv and removes this adapter.
> Symptom if forgotten: Serena reports `Unknown language server key: 'shell'`.

## Use in a Serena project (`.serena/project.yml`)

```yaml
ls_specific_settings:
  shell:
    shell_lsp_path: "/Users/visualval/.local/bin/shell-lsp"

language_servers:
  - shell
```

Verify with `serena project health-check <path>`.
