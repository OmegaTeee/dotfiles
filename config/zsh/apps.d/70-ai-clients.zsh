# Shared AI client defaults.
# Actual secret loading and process startup happen only when wrappers are invoked.

export OPENAI_MODEL="${PH_DAEMON_MODEL}"
export OPENROUTER_BASE_URL="https://openrouter.ai/api/v1"
export OPENROUTER_MODEL="openrouter/free"
# LM Studio model ids differ from llama.cpp router aliases (PH_DAEMON_MODEL).
# LM_STUDIO_API_URL is exported in core/10-environment.zsh.
export LM_STUDIO_MODEL="lfm2-1.2b-tool"
