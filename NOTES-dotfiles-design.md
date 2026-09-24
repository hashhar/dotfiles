# Dotfiles design notes

Findings from working through tool choice and layout. Everything marked
"verified" was tested against chezmoi v2.72.0, not recalled from documentation.

**Decision: chezmoi, new repo, bootstrapped on Windows/WSL first.**

Windows is the constraining platform. Building there first forces the hard cases
(no symlinks, scattered config roots, version-scoped paths) into the design
instead of bolting them on later. The previous attempt went mac/Linux-first and
ended with a separate Windows repo and a duplicated git config.

## Why chezmoi, after discounting the weak arguments

The multi-OS argument is weaker than it first appears. Most cross-platform
variation is whole-file: bash, zsh, and PowerShell profiles share no content,
and Windows app config lands in paths with no Unix counterpart. Whole-file
variation is what stow packages already express well.

Two arguments survive scrutiny:

1. **Per-file selection out of state-heavy directories.** GUI app config is a
   small named subset buried in a large state directory. Measured on one
   machine: a 12 GB app-support directory holding roughly 10 KB of versionable
   config, with a credentials file beside it. A directory symlink captures all
   of it. Opt-in per file is the only safe model here, and it is chezmoi's
   default.
2. **Computed paths.** IDE config directories are version-scoped and change on
   every upgrade. A template can compute the path. Stow cannot express it, and a
   pinned path fails silently: config simply stops arriving.

Everything else — permissions, encryption, `modify_` scripts — is convenience,
not justification.

## What stow does better

Worth knowing, so the choice stays honest:

- **Directory-level auto-capture.** Tree folding links the shallowest directory
  it can, so new files land in the repo with no action. chezmoi needs an
  explicit `chezmoi add` per file.
- **Direct editability.** The file in `$HOME` *is* the repo file. Drift cannot
  happen, and `git status` reports edits immediately. chezmoi copies, which is
  the entire reason a sync workflow is needed.
- **Simplicity.** No source-state DSL, no state database, no two-column status.
- **Profiles.** A package is a directory; `stow common work` selects a profile
  at apply time with no config file. This is a genuinely good mechanism.

Stow is ruled out by Windows, not by capability. Its symlinks require Developer
Mode or admin, POSIX-layer symlinks from Git Bash or MSYS are invisible to
native Windows applications, and Windows has no single target root to map a
package tree onto.

## The variation taxonomy

The deciding question for any config file is **whether variation lives between
files or inside them.**

| Shape | Mechanism |
|-------|-----------|
| Whole file differs by OS or profile | Separate source files; ignore per OS |
| A few lines differ inside a shared file | Template conditionals |
| Format supports includes (git, ssh, tmux) | Include a fragment; no templating needed |
| Format is executable (sh, vim, lua) | Runtime capability detection inside the file |
| App namespaces platform keys (VSCode) | Let the app do it |
| Declarative, no includes (JSON, TOML, plist) | Template, or `modify_` |

Capability detection deserves emphasis. `if ls --color >/dev/null 2>&1` is
better than testing `uname`, because it tracks what is actually available rather
than guessing from the platform name.

**Prefer the format's own mechanism over the dotfile manager's.** Git has
`[include]`, ssh has `Include`, tmux has `if-shell`. Using those keeps the
config portable to a machine that has no chezmoi on it yet.

## Lesson from the previous repo

Two long-lived profile branches were compared. They differed by 1494 lines, of
which 28 carried any OS or profile marker — roughly 2%. The rest was refactor
drift: a blank line here, `[` to `[[` there, a changed shebang. Two other
branches were byte-identical.

**Do not use branches for profiles.** Shared changes need merging forever, and
the noise buries the signal. Profile variation was concentrated almost entirely
in one file (`.ssh/config`) whose format has a native `Include` directive.

## Profile and machine identity

A machine declares what it is exactly once, at `chezmoi init`. A
`.chezmoi.toml.tmpl` at the source root prompts for the answer and writes the
untracked per-machine config:

```toml
{{ $profile := promptChoiceOnce . "profile" "Profile" (list "work" "personal") -}}
[data]
    profile = {{ $profile | quote }}
    wsl = {{ and (eq .chezmoi.os "linux") (.chezmoi.kernel.osrelease | lower | contains "microsoft") }}
```

The templated `.chezmoiignore` is the entire profile mechanism. A work machine
never materializes mpv config; a personal machine never materializes aws
config. Selection lives in one file, and the repo keeps one branch. This
replaces stow's package-selection model and the old profile branches.

Package selection is a profile decision too. The Brewfile and winget list read
the same `.profile` variable as the ignore file, so "work machine" has one
definition.

## Noticing new files

`chezmoi status` and `chezmoi diff` report managed files only. A new file in a
tracked directory is invisible to both, forever.

- `chezmoi unmanaged` is the discovery command. Alias it to run beside
  `status`, filtered (`grep -vE 'cache|history|\.DS_Store'`). Discovery that
  requires remembering does not happen.
- `exact_` directories invert ownership. A stray file appears in `status` as
  `_D`, which is visibility — but `apply` then deletes it. Right for a
  directory the repo wholly owns. Wrong for `~/.local/bin`: pipx, uv, and
  cargo install shims there. Move repo-owned scripts to their own directory
  before making anything exact.

## Verified chezmoi mechanisms

| Mechanism | Behaviour |
|-----------|-----------|
| `private_` | Target gets `0600`. Git does not track this; the prefix does |
| `readonly_` | Target gets `0444`. Breaks apps that rewrite the file |
| `executable_` | Sets the executable bit |
| `modify_` | Script; current contents on stdin, desired contents on stdout |
| `symlink_` | File contents are the link target. Must point outside the source tree |
| `.chezmoiignore` | Keeps repo-only files out of `$HOME`. Needed for every doc at the source root |

`modify_` behaviour, tested: app-owned keys pass through untouched; re-apply is a
true no-op; changes to undeclared keys do not appear in `chezmoi status` at all;
a change to a declared key is caught and reconverged without disturbing the
rest; a missing interpreter fails loudly and leaves the file untouched.

`modify_` is right for keys whose intent is fixed. It is wrong for keys the app
UI legitimately changes, because `apply` then silently reverts the UI change.
Sort keys into fixed-intent and UI-owned before declaring any of them.

`symlink_` plus `.chezmoiignore` on the pointed-at subtree reproduces stow's
directory model per-directory. Use it where a subtree is small and entirely
wanted. Never use it on a directory dominated by cache, state, or credentials.

## Traps

- **`re-add` skips templates silently.** Templated files never round-trip; edit
  them at the source.
- **`re-add` is how machine-local content leaks.** On a shared repo it pushes one
  machine's paths and identifiers to all of them. Read `chezmoi diff --reverse`
  before every `re-add`.
- **Deleting a file from the source orphans it in `$HOME`.** It vanishes from
  `chezmoi managed`, never appears in `chezmoi status`, and the stale copy
  lingers. Use `chezmoi forget` or `chezmoi destroy`.
- **Column-two `D` does not mean "source file deleted."** It comes from `remove_`
  entries, `.chezmoiremove`, or strays inside an `exact_` directory.
- **Two source directories targeting one `$HOME` must own disjoint files.** They
  coexist fine when disjoint. On an overlapping path each `apply` reverts the
  other, permanently.
- **Atomic writes sever symlinks.** A program that writes via temp file and
  rename replaces a symlink with a regular file, silently. Appends and in-place
  truncating writes follow the link.
- **`chezmoi add` only warns about secrets.** Use `--secrets error`.

## Application config classes

| Class | Approach |
|-------|----------|
| Plain text, stable path (git, mpv, shell) | Track directly. The easy case |
| Small config inside a large state directory | Track named files only. Never the directory |
| Version-scoped config path (JetBrains) | Prefer the app's own sync; a pinned path fails silently on upgrade |
| App ships cross-platform sync (VSCode, JetBrains) | Use it. It handles OS paths and extension lists better than a dotfile manager |
| Per-project config (Obsidian vaults) | Belongs in the project repo, not dotfiles. Exclude window-layout state |
| Extensions and plugins | A list to reinstall, not files to copy. Bootstrap script |
| Registry-backed on Windows (Picard via QSettings) | Steer to a file first: `picard --config-file`. Else the reg-export diff loop below |
| Randomized config path (Firefox profile dir) | A script resolves `profiles.ini` and drops `user.js`; `policies.json` covers machine policy |

Machine state is routinely interleaved with config in the same directory and
format — window layouts, usage history, tokens. Filter per file, not per
directory.

**Steer the app toward `$HOME` before adding manager machinery.** Most apps
have a knob — an environment variable, a flag, a shortcut argument. Every app
pulled into the one managed tree removes a special case from the repo.
Examples: mpv reads `MPV_HOME` (delete `portable_config` first; beside the exe
it wins over everything), Picard takes `--config-file`, Firefox reads a
dropped `user.js`.

## Windows notes

- **Line endings.** `.gitattributes` sets `* text=auto`; Windows clones set
  `core.autocrlf=input`. The old windows-dotfiles repo learned this the hard
  way; start with it.
- **Links.** Directory junctions (`mklink /J`) need no admin rights and no
  Developer Mode. Real symlinks need Developer Mode. POSIX-layer symlinks from
  Git Bash or MSYS are invisible to native applications.
- **Files on other drives.** chezmoi manages one destination tree per
  instance, `~` by default. `D:\software\mpv_config` is outside its world.
  In order of preference: steer the app to `$HOME`; junction the external
  path into the managed tree; a second source-and-destination pair (disjoint
  files only — see Traps); a `run_onchange_` copy script, which drops those
  files out of `status` and `diff` entirely.
- **winget DSC provisions the machine, it does not configure apps.** It
  installs packages, flips OS toggles, and writes registry keys through
  generic resources. It knows no app schemas. It is the registry analogue of
  macOS `defaults`, not a config manager. Use `winget export` for the package
  list.

## Packages and non-file state

Package lists are data files beside the config: a Brewfile at
`~/.config/homebrew/Brewfile` (`brew bundle --global` reads it there), a
winget export on Windows, an apt list on Linux. A `run_onchange_` script
embeds the list's hash in a comment, so editing the list re-runs the install:

```sh
# Brewfile hash: {{ include "dot_config/homebrew/Brewfile" | sha256sum }}
brew bundle --global
```

`defaults` domains and the registry change behind chezmoi's back. A UI toggle
never reaches `chezmoi status`, so desired-state needs a discovery loop:
snapshot, toggle the setting in the UI, diff, copy the surfaced key into the
`run_onchange_` defaults script. `snapshot-defaults.sh` and `check-drift.sh`
from ansible-workstation are that loop for macOS and move into `bin/` now,
independent of the rest. `reg export` plus diff is the Windows analogue.

ansible-workstation converts later, not now. Ansible has no native Windows
control node, so its roles can never become the profile mechanism for the
whole fleet, and its idempotence is free anyway — `brew bundle` and
`defaults write` are safe to re-run. The conversion is mechanical
(package YAML → Brewfile, `osx_defaults` tasks → `defaults write` lines,
shell scripts move unchanged). Do it when a second mac appears or friction
demands.

## Seeding order and cutover

Seed in this order, proving each step on both sides of the WSL boundary:

1. `.chezmoi.toml.tmpl`, templated `.chezmoiignore`, `.gitattributes`.
2. git config, with `[includeIf "gitdir:..."]` for the work/personal identity
   split.
3. Shell config, capability-detected.
4. One AppData-targeted app (mpv is a good guinea pig) to prove per-OS path
   mapping.
5. The winget package list under a `run_onchange_` script.

Windows and WSL are two machines: two homes, two chezmoi instances, one repo
cloned twice. A single laptop therefore exercises `os=windows`,
`os=linux` + `wsl=true`, and the profile prompt — most of the test matrix.

Cutover: once the skeleton works on both, `chezmoi init` the mac as
`profile=work`, port content file-by-file, archive the old repo. Port content,
not history. SYNC.md and the scrub discipline — placeholders in the repo,
machine-local fragments untracked, `--secrets error` — are founding documents
of the new repo, not lessons to relearn after an incident.

## Rules for the new repo

1. Bootstrap and test on Windows and WSL before adding macOS.
2. Keep a per-machine, untracked `chezmoi.toml` carrying `[data]` for profile and
   any machine-local values.
3. Prefer format-native includes over templates.
4. Never run bare `chezmoi re-add` or `chezmoi apply --force`.
5. Track secrets through encryption or an untracked local fragment. Never let a
   fragment's content reach a public repo.
6. Decide per file which side is authoritative, and record it. Revisit only when
   the app's behaviour changes.
7. Steer apps toward `$HOME` with their own knobs before special-casing them
   in the repo.
8. Force LF everywhere: `* text=auto` in `.gitattributes`,
   `core.autocrlf=input` on Windows clones.
