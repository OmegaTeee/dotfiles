I've moved the dotfiles to an XDG layout, added a Colima test harness and added the Headroom shortcuts. Your live home is untouched: I only ran the sync with `--dry-run`, and nothing is committed.

**Run it yourself when ready:**

```zsh
cd ~/workspaces/dotfiles
./scripts/sync-home.zsh --dry-run   # 2 files change, 4 get backed up (preview above)
./scripts/sync-home.zsh
exec zsh && zsh-doctor
hr-lms-health
```

## What changed

- **Layout:** the repo has no dot-named folders now.
  - `home/zshenv` installs as `~/.zshenv`, the only Zsh file left in `~`. It sets the `XDG_*` variables and `ZDOTDIR=~/.config/zsh`.
  - `config/zsh/` now holds `.zshrc` and `.zprofile`.
  - Colima settings are in `config/colima/linux-vm/colima.yaml`.
  - The key remap agent is in `macos/LaunchAgents/`.
- **[scripts/sync-home.zsh](../scripts/sync-home.zsh)** replaces `sync-zsh-home.zsh`.
  - It has `--dry-run` and `--home DIR` options, and skips anything already identical.
  - Backups go to `~/.local/state/dotfiles/backups/<epoch>/`. That differs from the plan, so `~/.config` doesn't fill up with backup folders.
  - It retires `~/.zshrc` and `~/.zprofile` into that backup, because Zsh no longer reads them.
- **[scripts/test-in-colima.zsh](../scripts/test-in-colima.zsh)**, also available as `colima-test`, tests the repo in a throwaway Ubuntu container on `linux-vm`. It sends your working tree in as a tar stream and bypasses Docker's Keychain prompt.
- **Headroom:**
  - Aliases such as `hr-lms-restart` run `headroom install restart --profile visualval-lmstudio`.
  - There are matching `-start`, `-stop`, `-status`, `-health` and `-logs` aliases for `lms` and `init`, plus a general `headroom-deploy` with tab completion.
  - The non-secret `HEADROOM_*` settings from Headroom's old `~/.zshrc` block now live in `apps.d/20-headroom.zsh`.
- **Secrets:** I removed the plaintext `LM_API_TOKEN` and `HF_TOKEN` from `10-environment.zsh`. Both are already in your Keychain and loaded by `with_secrets ai`. `home/headroom` is now gitignored.

## Problems found and fixed along the way

- **History would have been lost:** with `ZDOTDIR`, history would have moved into the folder that sync replaces. It now lives in `~/.local/state/zsh/history`, and your existing history is copied there once.
- **Modules wrongly marked failed:** the npm and pnpm PATH modules counted as failed whenever their folder was missing, because they ended with a `[[ -d … ]] &&` test.
- **Dangling theme symlink:** `themes/powerlevel10k` points into a specific Homebrew version. On Linux it dangles, which made the sync think the config had always changed.
- **Homebrew completions:** your existing `~/.zshenv` added `/opt/homebrew/share/zsh/site-functions` and argcomplete's folder. Overwriting it would have dropped completions for brew-installed tools, so both entries are now in `60-completions.zsh`.
- **Key remap symlink:** the installed plist is a symlink to the copy in `/Library/LaunchAgents`. The sync now leaves a symlink to identical content alone instead of replacing it, which could have loaded the agent twice.
- **Correction to the plan:** `linux-vm` mounts no host folders at all, so the warning about a writable `$HOME` in the VM was wrong.

## Checks

- **Colima harness passes:**
  - all 24 modules load with 0 failures;
  - a second sync changes nothing;
  - a second shell start recompiles nothing;
  - the sandbox home contains only `.zshenv`, `.config`, `.local`, `.cache` and `.colima`.
- **On the Mac, in a sandbox home:** `hr-lms-health` and `hr-init-health` both report healthy. `headroom install status --profile visualval-lmstudio` against your real home reports running.
- **Repo checks:** `zsh -n` passes on every file. A search finds no token literals anywhere in the repo.

## Still for you to decide

- **Rotate the LM Studio and HF tokens.** They are still in plaintext in `~/.headroom/deploy/*/run-headroom.sh`, `manifest.json` and `~/.profile`, which Headroom manages, so I didn't touch them.
- **`config/zsh/themes/`** isn't used by anything, and its symlink will break on the next `brew upgrade`. I'd delete it.
- **If you run `headroom install apply` again,** it will write a new block to `~/.zshrc`, which Zsh no longer reads. Copy any new values into `20-headroom.zsh` by hand.
- **I adopted your live `~/.p10k.zsh` (pure style) as the repo copy,** so your prompt won't change after the sync.
