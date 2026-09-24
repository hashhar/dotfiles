# Syncing chezmoi

A periodic checklist for reconciling `$HOME` with this repo. The direction of
each change matters, so nothing here runs without naming a target.

## The one rule

Never run bare `chezmoi re-add` or `chezmoi apply --force`. Always name the
file. `re-add` with no arguments pulls *every* drifted file in `$HOME` into the
repo, and some of that drift is content this repo deliberately does not carry.

Worked example. Three files drifted on 2026-08-29:

| File | `$HOME` had | Repo had |
|------|-------------|----------|
| `.claude/bin/claude-daily-summary.py` | an internal project path | a public placeholder |
| `.local/bin/transcript-extract` | an internal project path | a public placeholder |
| `.zshrc` | a literal `AWS_PROFILE` value | `source ~/.zshrc.local` |

The `$HOME` copies were the pre-scrub originals. A bare `re-add` would have
re-committed the work identifiers that a history rewrite removed. The repo was
correct in all three cases; the fix was `apply`, not `re-add`.

## One-time setup

`chezmoi merge` drives `vimdiff` by default, which is a poor fit for the JSON
files that need merging most often. Set a merge tool in
`~/.config/chezmoi/chezmoi.toml`, which this repo does not track:

    [merge]
    command = "nvim"
    args = ["-d", "{{ .Destination }}", "{{ .Source }}", "{{ .Target }}"]

The panes are destination, source, target. Edit the **source** pane; that is the
copy the repo keeps.

## Reading `chezmoi status`

Two columns. The first compares the last state chezmoi wrote against what is on
disk now. The second compares what is on disk against the target, and tells you
what `apply` will do.

| Output | Meaning | Action |
|--------|---------|--------|
| `_M` | Repo changed. `$HOME` is untouched. | `chezmoi apply <path>` |
| `M_` | `$HOME` changed but already matches the target. | Nothing to do. |
| `MM` | Both sides changed. | `chezmoi merge <path>` |
| `_A` | Repo has a file `$HOME` lacks. | `chezmoi apply <path>` |
| `_D` | A `remove_` entry, a `.chezmoiremove` line, or a stray file inside an `exact_` directory. | `chezmoi apply <path>` deletes it |

`_` is a space. Use `chezmoi status -p absolute` for paths you can paste into
another command.

Deleting a file from the source directory produces no status line at all. The
file stops being managed and stays in `$HOME` untouched. See Traps.

## The loop

1. **Pull**, if another machine writes to this repo.

       chezmoi git -- pull --rebase

2. **Survey.**

       chezmoi status -p absolute

3. **Review each side separately.** The forward diff reads repo-to-`$HOME`,
   which is what `apply` will do. The reverse diff reads `$HOME`-to-repo, which
   is what `re-add` would capture.

       chezmoi diff <path>            # what apply will change
       chezmoi diff --reverse <path>  # what re-add would capture

   Read the reverse diff before every `re-add`. That is the step that catches
   secrets, machine-local paths, and work identifiers.

4. **Resolve every `MM` first.** Do this before any `apply`. An `apply` on an
   `MM` file discards the `$HOME` side with no error, and the following `re-add`
   then captures nothing because the file already matches the target. The data
   is gone and the status is clean.

       chezmoi merge <path>

   `chezmoi status` must show no `MM` before you continue.

5. **Push repo to `$HOME`.** Dry-run first.

       chezmoi apply -n -v <path>
       chezmoi apply <path>

6. **Pull `$HOME` into the repo**, one target at a time.

       chezmoi re-add <path>

7. **Adopt new files.** `re-add` only updates files already managed; it will not
   add new ones.

       chezmoi unmanaged | grep -v -E 'cache|history|\.DS_Store'
       chezmoi add --secrets error <path>

8. **Commit.**

       chezmoi git -- add -A
       chezmoi git -- commit
       chezmoi git -- push

## Which side wins, per file

Decide this once per file rather than rediscovering it each sync.

| Files | Truth | Sync with |
|-------|-------|-----------|
| `dot_zshrc`, `dot_config/**`, `dot_claude/CLAUDE.md`, `dot_local/bin/*`, `dot_claude/bin/*`, hooks, statusline | Repo | `apply` |
| `dot_claude/private_settings.json` | Neither | `merge` |
| `~/.zshrc.local`, `~/.claude/skills/work-pulse/context.md` | `$HOME` only | Never track |

`~/.claude/settings.json` sits at `MM` as its steady state. Claude Code rewrites
it during sessions, and the repo picks up changes committed from other machines.
Neither side is authoritative, so it always wants a merge. On 2026-08-29 `$HOME`
held a `"model": "sonnet"` the repo lacked while the repo held plugin
enablements `$HOME` lacked. Either one-way sync would have dropped real
settings.

## Traps

- **`re-add` skips templates silently.** It will not overwrite a `.tmpl` source.
  Once per-OS templates exist for Windows and WSL, those files need editing at
  the source and will never round-trip through `re-add`.
- **`re-add` is how machine-local content leaks across machines.** On a shared
  mac/Windows/WSL repo, a `re-add` of a non-templated file pushes one machine's
  paths and identifiers to all of them. The scrub example above is the
  single-machine version of this.
- **`re-add` ignores anything that is not a file.** Directories and symlinks are
  skipped.
- **Deleting a file from the source orphans it in `$HOME`.** It vanishes from
  `chezmoi managed` and never appears in `chezmoi status`, so the stale copy
  lingers unnoticed. Use `chezmoi forget` to stop managing a file while keeping
  the `$HOME` copy, or `chezmoi destroy` to remove both sides.
- **`chezmoi add` only warns about secrets by default.** Use `--secrets error`.
- **Repo-only documentation needs a `.chezmoiignore` entry**, or chezmoi applies
  it to `$HOME`. That is why `README.md`, `LICENSE.md`, and this file are listed
  there.
