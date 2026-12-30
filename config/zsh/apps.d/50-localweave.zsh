# LocalWeave core router (launchd com.localweave.router on :9100).
# Deploy clone: ~/.local/share/localweave. Source and installers:
# ~/workspaces/OmegaTee/LocalWeave. Replaces the retired PromptHub (:9090).
#
# The deploy venv is deliberately not put on PATH: it carries its own python,
# httpx, hf and fastapi, which would shadow the user's tools in every shell.

# kickstart fails once the service has been booted out, so fall back to
# bootstrapping it from its plist.
alias localweave-router='launchctl kickstart -k gui/$(id -u)/com.localweave.router 2>/dev/null || launchctl bootstrap gui/$(id -u) ~/Library/LaunchAgents/com.localweave.router.plist'
alias localweave-router-stop='launchctl bootout gui/$(id -u)/com.localweave.router'
alias localweave-health='curl --fail --silent --show-error http://127.0.0.1:9100/health'
alias localweave-logs='tail -f "${XDG_STATE_HOME:-$HOME/.local/state}/localweave/localweave.log"'
