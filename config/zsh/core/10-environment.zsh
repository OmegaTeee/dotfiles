# Shared non-secret environment.

# Where this dotfiles repo lives. Used by colima-setup, colima-test, etc.
export DOTFILES_REPO_ROOT="${DOTFILES_REPO_ROOT:-$HOME/workspaces/dotfiles}"

export MAGICK_HOME="/opt/homebrew"
export AUTOTRACE="/opt/homebrew/bin/autotrace"

export UV_TOOL_DIR="${HOME}/uv-tools"
export UV_CACHE_DIR="${HOME}/uv-cache"

export PYTORCH_ENABLE_MPS_FALLBACK=1

export RTK_HOOK_AUDIT=1

# LocalWeave core router (launchd com.localweave.router). LOCALWEAVE_URL is
# the name LocalWeave's bridge and packages read; PH_ROUTER_URL is the old
# PromptHub name, kept so existing scripts keep working.
export LOCALWEAVE_URL="${LOCALWEAVE_URL:-http://127.0.0.1:9100}"
export PH_ROUTER_URL="$LOCALWEAVE_URL"
# llama.cpp router alias for the small transform daemon (presets.ini).
# LM Studio's id for the same model is lfm2-1.2b-tool (set in apps.d/70-ai-clients.zsh).
export PH_DAEMON_MODEL="daemon"

export LM_STUDIO_API_URL="http://127.0.0.1:1234/v1"
export LM_STUDIO_API_KEY="$LM_API_TOKEN"

# Tokens (LM_API_TOKEN, HF_TOKEN, ...) are NOT exported here. They come from
# the macOS Keychain per command: `with_secrets ai <cmd>` (core/40-secrets.zsh).

export HF_TOKEN="$HF_TOKEN"
export HF_HUB_CACHE="${XDG_CACHE_HOME:-$HOME/.cache}/huggingface/hub"
export HF_HUB_OFFLINE=0

export PROJECT_FOLDER="${HOME}/workspaces"
export RAPID_MLX_TELEMETRY=0
