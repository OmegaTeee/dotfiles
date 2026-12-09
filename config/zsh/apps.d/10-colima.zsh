# Colima integration.

# Keep existing VM state at its original path when XDG config is also set.
if [[ -z ${COLIMA_HOME:-} && -d $HOME/.colima ]]; then
  export COLIMA_HOME="$HOME/.colima"
fi

# Colima reads COLIMA_PROFILE as the default for --profile/-p, so every bare
# `colima …` (the colima-* functions, the hook below, colima-test) targets
# linux-vm. Pass -p explicitly to reach another profile, e.g. `colima-start -p default`.
export COLIMA_PROFILE="${COLIMA_PROFILE:-linux-vm}"

# Only used by the opt-in auto-start hook below. PROJECT_FOLDER comes from
# core/10-environment.zsh (set up for a devcontainer experiment, see TODOs.md).
export COLIMA_PROJECT_ROOT="${COLIMA_PROJECT_ROOT:-$PROJECT_FOLDER}"

autoload -Uz add-zsh-hook

_colima_chpwd_hook() {
  emulate -L zsh

  [[ ${ZSH_AUTO_START_COLIMA:-0} == 1 ]] || return 0
  [[ $PWD == ${COLIMA_PROJECT_ROOT}(|/*) ]] || return 0
  (( $+commands[colima] )) || return 0

  command colima status >/dev/null 2>&1 ||
    command colima start >/dev/null 2>&1
}

add-zsh-hook chpwd _colima_chpwd_hook
