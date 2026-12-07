# Dotfiles

My dotfiles, managed with [chezmoi](https://chezmoi.io).

## Setup

1. [Install chezmoi](https://chezmoi.io/install/).
2. Run:
   ```sh
   chezmoi init --apply https://github.com/hashhar/dotfiles.git
   ```
3. Find any private config files that need to be filled in:
   ```sh
   find $(chezmoi source-path) -name "*.example.md"
   ```
   For each result, copy it to the same path without `.example` and fill in your values, then re-run `chezmoi apply`.

## Structure

| Path | Description |
|------|-------------|
| `dot_claude/` | Claude Code config |
| `dot_claude-personal/` | Second Claude Code config dir. Shares `CLAUDE.md` with `dot_claude/` |
| `dot_config/git/` | Git config with per-context identity routing via `includeIf` |
| `dot_config/private_jj/` | jj config with the work identity scoped to starburstdata repos |
| `dot_local/bin/` | Personal scripts |
| `dot_zshrc` | zsh config |
| `dot_config/tmux/` | tmux config (plugins via TPM) |
| `dot_config/ghostty/` | Ghostty terminal config |

## License

MIT
