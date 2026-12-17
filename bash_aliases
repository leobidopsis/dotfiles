# Basic file navigation
alias ..="cd .."
alias ...="cd ../.."
alias ....="cd ../../.."

# Common enhancements
alias ls="ls -G"
alias ll="ls -GFh"
alias la="ls -AGh"
alias grep="grep --color=auto"
alias gs="git status"

# Claude Code shortcuts
# Plain `claude` / `dclaude` use the claude.ai subscription (needed for the
# Fireflies/Slack/Notion/Gmail connectors). The -aws variants route through
# AWS Bedrock instead; claude.ai connectors are not available there.
alias dclaude='claude --dangerously-skip-permissions'
alias claude-aws='CLAUDE_CODE_USE_BEDROCK=1 AWS_REGION=us-east-1 AWS_PROFILE=default claude'
alias dclaude-aws='claude-aws --dangerously-skip-permissions'

# Other agent CLIs
alias dagy='agy --dangerously-skip-permissions'
alias ycodex='codex --yolo'
