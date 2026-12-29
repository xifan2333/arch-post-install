# Agent Instructions & Project Index

This repository is the single source of truth for a personal Arch Linux desktop environment adhering strictly to Suckless and Unix philosophies.

---

## 1. Project Structure & Edit Locations

Always edit source files within this repository. The `~/.config` and `~/.local` directories are symlinks managed by mise bootstrap.

| Goal | Target File / Directory |
| --- | --- |
| Repo dev tools & linters | `mise.toml` → `[tools]` |
| System services, hooks & privileged files | `dotfiles/.config/mise/conf.d/10-system.toml` |
| Machine packages (pacman & aur) | `dotfiles/.config/mise/conf.d/20-packages.toml` |
| Dotfile symlink mappings | `dotfiles/.config/mise/conf.d/30-dotfiles.toml` |
| Pre-packages bootstrap hook | `dotfiles/.config/mise/hooks/pre-packages.sh` |
| Post-dotfiles runtime hook | `dotfiles/.config/mise/hooks/post-dotfiles.sh` |
| Window manager (paddy) & desktop rules | `dotfiles/.config/paddy/` |
| State collectors & CLI tools | `dotfiles/.local/bin/` |
| Dotfile sources | `dotfiles/` (never edit target symlinks directly) |

---

## 2. Progressive Disclosure: Reference Index

Detailed architectural principles, development workflows, and specifications are maintained in dedicated reference documents. **Always read the matching reference file before performing relevant tasks**:

| Topic & Task Trigger | Reference Document | Purpose & Scope |
| --- | --- | --- |
| **Architecture & CLI Standards**<br>*(Writing scripts, application launch/reload/stop, UWSM, UI strategy, i18n, design principles)* | [`.agents/skills/arch-dev/references/principles.md`](.agents/skills/arch-dev/references/principles.md) | Supreme architectural principles, mandatory UWSM/systemd desktop lifecycle ownership (§1.4), Unix/Suckless standards, Language hierarchy (`bash > python`), Custom Scripts (`custom-<domain>`), zero-hardcoding & XDG paths, Standard I/O, UI selection hierarchy (`fuzzel > zenity > GTK`), and menu layout/alignment specs. |
| **Development Lifecycle (SOP)**<br>*(Opening PRs, branch lifecycle, task planning, merging)* | [`.agents/skills/arch-dev/references/issue-pr-workflow.md`](.agents/skills/arch-dev/references/issue-pr-workflow.md) | Mandatory closed-loop development SOP: Dual-Planning model (Phase A task plan vs Phase B quality check), strict chronological flow (Issue -> Draft PR -> Single-task loop -> Quality gate -> Atomic commit -> Unified merge). |
| **Quality Gates & Linters**<br>*(Pre-commit, hk hooks, formatters, tasks, commit-msg)* | [`.agents/skills/arch-dev/references/workflows.md`](.agents/skills/arch-dev/references/workflows.md) | Git hooks (`hk.pkl`), scoped checks (`mise run check:plan`, `mise run check:changed`), auto-fixing (`mise run fix`), linters/formatters catalogue, and Conventional Commits enforcement. |
| **Mise Declarative Spec**<br>*(Adding packages, services, bootstrap hooks, dotfile maps)* | [`.agents/skills/arch-dev/references/mise-structure.md`](.agents/skills/arch-dev/references/mise-structure.md) | The two-layer mise configuration model, declarative package definitions (`pacman:` / `aur:`), declarative services, and lifecycle hooks (`pre-packages.sh`, `post-dotfiles.sh`). |
| **Desktop Environment & Operations**<br>*(River WM, keybindings, hardware, audio, IME)* | [`.agents/skills/arch-guide/SKILL.md`](.agents/skills/arch-guide/SKILL.md) | Machine setup guide, River WM operations, layer-shell integration, Fcitx5 + Rime IME, audio routing, and hardware controls. |

---

## 3. Core Working Rules for Agents

1. **Closed-Loop Chronological Workflow**: Never write code directly on `main`. Every change must trace: `gh issue create/view` → `git checkout -b <branch>` → empty commit → `gh pr create --draft` → single-task atomic commits → `gh pr checks` → `gh pr ready` → `gh pr merge --squash --delete-branch`.
2. **Quality Gate Pre-check**: Run `mise run check:plan` to preview linters and `mise run check:changed` before committing. Use `mise run fix` for auto-formatting.
3. **Commit Messages**: Strictly follow Conventional Commits (`feat:`, `fix:`, `refactor:`, `chore:`, `docs:`, `style:`) with header $\le 100$ characters.
4. **Local Research First**: Speculative web searches are strictly prohibited. Always check `man <tool>` → `<tool> --help` → clone and inspect source in `~/Code/<repo>`.
5. **Mandatory Desktop Lifecycle Ownership**: Repository-owned entrypoints must launch independent desktop applications through `uwsm app`. Graphical background components must have session-bound systemd user units; reuse existing native systemd/D-Bus services. Helpers inherit their owning unit. Use native lifecycle interfaces or precisely targeted unit operations, and fail explicitly if required UWSM is unavailable. Read [principles.md §1.4](.agents/skills/arch-dev/references/principles.md) before changing launch, reload, or stop behavior.
