---
name: arch-guide
description: >
  REQUIRED when provisioning a machine, restoring the desktop environment after
  archinstall, managing system packages, configuring system services, or using
  the River suckless desktop environment. Use whenever running mise bootstrap,
  declaring official pacman or AUR packages in dotfiles/.config/mise/conf.d/20-packages.toml,
  configuring system services or privileged files in 10-system.toml, mapping
  dotfiles in 30-dotfiles.toml, configuring paddy window manager, Fcitx5 + Rime
  Chinese IME, ThinkPad hardware controls, or audio/multimedia. Trigger on: 恢复桌面,
  archinstall 装机后, 安装软件/添加包, 配置系统服务, River/paddy桌面使用, 快捷键说明,
  中文输入法, dotfiles管理.
---

# Arch Post-Install: Machine Setup & Desktop Guide

This skill provides operational guidance for restoring a fully configured Arch Linux + River desktop workstation on a newly installed machine and managing system packages, services, and dotfiles.

## Start Here

Read the matching reference before modifying system configuration:

- [`references/post-install-guide.md`](references/post-install-guide.md) — complete step-by-step restoration from minimal archinstall to running desktop.
- [`references/river-desktop.md`](references/river-desktop.md) — River 0.4+ Compositor + WM architecture, layer shell, and collector/display separation.
- [`references/custom-cli.md`](references/custom-cli.md) — desktop command usage, font/wallpaper state, direct UWSM launch, service lifecycle, image streams, and recording diagnostics.
- [`references/dotfiles.md`](references/dotfiles.md) — editing dotfiles safely (symlink model, source-over-target, `symlink-each`).
- [`references/related-projects.md`](references/related-projects.md) — companion tools and boundaries (`pi-quotas`, `vcam`).

## 1. One-Command Machine Provisioning

On a clean machine after `archinstall`:

```bash
curl https://mise.run | sh
export PATH="$HOME/.local/bin:$PATH"

git clone https://github.com/xifan2333/arch-post-install.git ~/Code/arch-post-install
cd ~/Code/arch-post-install

mise trust
mise bootstrap --yes
```

Log out and log back into TTY1. The environment launches `river` automatically.

## 2. Declarative Machine Configuration Cheatsheet

Always edit the declarative sources in `dotfiles/.config/mise/conf.d/`:

### Adding Packages (`dotfiles/.config/mise/conf.d/20-packages.toml`)

Mise natively manages official Arch packages and AUR packages side by side:

```toml
[bootstrap.packages]
# Official pacman packages
"pacman:foot" = "latest"
"pacman:pipewire" = "latest"

# AUR packages (installed automatically via yay)
"aur:karing-bin" = "latest"
"aur:tencent-wechat" = "latest"
```

Preview changes before applying:
```bash
mise bootstrap packages status
mise bootstrap plan
```

### Managing System Services (`dotfiles/.config/mise/conf.d/10-system.toml`)

Declare systemd system services state directly:

```toml
[bootstrap.services.bluetooth]
state = "running"
enabled = true

[bootstrap.services.systemd-timesyncd]
state = "running"
enabled = true
```

### Managing Dotfiles (`dotfiles/.config/mise/conf.d/30-dotfiles.toml`)

Map configuration directories from `dotfiles/` into `$HOME`:

```toml
[settings]
dotfiles.default_mode = "symlink"

[dotfiles]
"~/.config/foot" = { source = "../../dotfiles/.config/foot", mode = "symlink-each" }
"~/.config/paddy" = { source = "../../dotfiles/.config/paddy", mode = "symlink-each" }
```

Apply dotfile updates:
```bash
mise bootstrap dotfiles apply
```

## 3. Chinese Input Method (Fcitx5 + Rime)

- Schema: **Wanxiang Flypy (万象小鹤双拼)** from `archlinuxcn/rime-wanxiang-flypy`.
- Auto-Deployment: A pacman hook (`/etc/pacman.d/hooks/rime-wanxiang-deploy.hook`) automatically redeploys Rime when dictionary or schema packages update.
- Theme: Standalone custom theme synchronized via `custom-theme refresh`.

## 4. Hardware Controls (ThinkPad & Intel GPU)

Non-root write permissions are granted via `/etc/tmpfiles.d/`:
- **ThinkPad Fan**: `/proc/acpi/ibm/fan` controlled via `custom-hardware fan [status|auto|0-7]`.
- **Intel GPU Frequencies**: Controlled via `custom-hardware gpu [status|auto|max]`.

## 5. Desktop CLI

All 18 repository-owned desktop utilities use `custom-<domain>`; legacy command aliases have been removed (screenshots & OCR are handled natively by `mark-shot`):
- `custom-theme set <name>` / `custom-theme menu`: switch desktop themes.
- `custom-hardware fan` / `custom-hardware gpu`: inspect/control hardware.
- `custom-i18n get <key>`: query localized strings.
- `custom-font menu` / `custom-font current`: select or inspect desktop fonts.
- `custom-record start record` / `custom-record start stream`: start mutually exclusive recording or streaming; `custom-record stop` stops either mode.
- `custom-camera toggle`: webcam PIP floating player.
- `custom-captions toggle`: real-time live captions overlay.
