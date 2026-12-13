This repo is a chezmoi source directory. Files in `$HOME` are deployed copies.

- Edit the source file here. `chezmoi apply` overwrites an edit made in
  `$HOME` and `git status` never shows that edit. Find the source with
  `chezmoi source-path <target>`.
- Prefixes carry attributes: `~/.claude/statusline.sh` comes from
  `dot_claude/executable_statusline.sh`.
- If a deployed copy was edited by mistake, pull the change back with
  `chezmoi add <target>`. Then check that `chezmoi status` is empty for it.
- `modify_` scripts own only some keys of a file. Run `chezmoi diff <target>`
  before applying one.
- `SYNC.md` has the full procedure for resolving drift.
