# llama.cpp integration.

export LLAMA_CPP_HOME="${HOME}/llama.cpp"
export LLAMA_CACHE="${HOME}/.cache/llama.cpp"

export LLAMA_ARG_FLASH_ATTN=1
export LLAMA_ARG_CACHE_TYPE_K=q8_0
export LLAMA_ARG_CACHE_TYPE_V=q8_0
# export GGML_METAL_NO_RESIDENCY=1

[[ -d "$LLAMA_CPP_HOME/build/bin" ]] &&
  path=("$LLAMA_CPP_HOME/build/bin" $path)

alias llama-server="${LLAMA_CPP_HOME}/build/bin/llama-server"
alias llama-cli="${LLAMA_CPP_HOME}/build/bin/llama-cli"
alias llama-bench="${LLAMA_CPP_HOME}/build/bin/llama-bench"
alias llama-simple="${LLAMA_CPP_HOME}/build/bin/llama-simple"

# llama.cpp router control shortcuts (launchd com.localweave.llama-router on
# :9180; scripts live in ~/workspaces/OmegaTee/LocalWeave/packages/llama-router,
# linked into ~/.local/bin by its install-links.zsh). Agents that want tool
# output compressed can use the headroom proxy on :9170 instead.
export LLAMA_ROUTER_URL="${LLAMA_ROUTER_URL:-http://127.0.0.1:9180}"

alias lr-status='llama-status'
alias lr-load='llama-load'
alias lr-unload='llama-unload'
alias lr-restart='llama-restart'

# Ornith harness (memory + RAG + docs grounded Q&A, :9180 ornith alias).
# Canonical code in ~/workspaces/OmegaTee/LocalWeave/packages/ornith-harness;
# local/bin/ornith-harness (synced) puts it on PATH.
alias hask='ornith-harness ask'
alias hstatus='ornith-harness status'
