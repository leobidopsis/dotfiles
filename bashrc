# Only run in interactive shells
[[ $- != *i* ]] && return 0

# Ghostty shell integration — must go at the very top
if [ -n "${GHOSTTY_RESOURCES_DIR-}" ]; then
  builtin source "${GHOSTTY_RESOURCES_DIR}/shell-integration/bash/ghostty.bash"
fi

# Wezmux: capture the pane tty so agent hooks (Claude Code, Codex) can emit
# OSC 7777/9 even when the agent runs them detached. Claude Code 2.1.143+ runs
# hooks without a controlling tty, so `printf > /dev/tty` fails and the sidebar
# never gets status. Wezmux only sets WEZMUX_TTY for zsh, so mirror it for bash.
if [[ -n "${WEZTERM_PANE:-}" && -z "${WEZMUX_TTY:-}" ]]; then
  __wezmux_tty="$(tty 2>/dev/null)"
  if [[ -n "$__wezmux_tty" && "$__wezmux_tty" != "not a tty" && -w "$__wezmux_tty" ]]; then
    export WEZMUX_TTY="$__wezmux_tty"
  fi
  unset __wezmux_tty
fi

# Reduce history size for performance
export HISTSIZE=500
export HISTFILESIZE=1000

# # Source blerc early to set up ble.sh
# if [ -f ~/.blerc ]; then
#   source ~/.blerc
# fi

# Add uv (uutils/coreutils) if installed via Homebrew
if command -v uutils-coreutils >/dev/null 2>&1; then
  export PATH="$(brew --prefix uutils-coreutils)/libexec/gnubin:$PATH"
fi

# Load ble.sh without attaching immediately
# (Skip in Warp — its input handling conflicts with ble.sh and causes prompt duplication)
if [[ "$TERM_PROGRAM" != "WarpTerminal" ]] && [ -f "${HOME}/.local/share/blesh/ble.sh" ]; then
  source "${HOME}/.local/share/blesh/ble.sh" --noattach
fi

# Initialize Starship prompt
export STARSHIP_CONFIG="$HOME/.config/starship.toml"
if command -v starship >/dev/null 2>&1; then
  eval "$(starship init bash)"
  # Blank line before each prompt is handled by starship's add_newline
fi

# direnv — auto-activate project venvs on cd
if command -v direnv >/dev/null 2>&1; then
  eval "$(direnv hook bash)"
fi

# Attach ble.sh to enable its editing features (skip in Warp)
[[ "$TERM_PROGRAM" != "WarpTerminal" ]] && [[ ${BLE_VERSION-} ]] && ble-attach

# Source aliases
if [ -f "$HOME/.bash_aliases" ]; then
  source "$HOME/.bash_aliases"
fi

# Source custom functions
if [ -f "$HOME/.bash_functions" ]; then
  source "$HOME/.bash_functions"  
fi


# source "/Users/lstrouk/stack/dotfiles/shell/init.sh"
. "$HOME/.cargo/env"

# HGI CLI
export PATH="/Users/lstrouk/.hgi/bin:$PATH"

# Claude Code shortcuts
# Plain `claude` / `dclaude` use the claude.ai subscription (needed for the
# Fireflies/Slack/Notion/Gmail connectors). The -aws variants route through
# AWS Bedrock instead; claude.ai connectors are not available there.
alias dclaude='claude --dangerously-skip-permissions'
alias claude-aws='CLAUDE_CODE_USE_BEDROCK=1 AWS_REGION=us-east-1 AWS_PROFILE=default claude'
alias dclaude-aws='claude-aws --dangerously-skip-permissions'
