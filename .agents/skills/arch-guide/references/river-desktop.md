# River 0.4+ Suckless Desktop Environment

This reference documents the River 0.4+ desktop architecture, component boundaries, and daily operation.

---

## 1. Compositor vs. Window Manager Separation

River 0.4+ is a non-monolithic Wayland compositor:
- **`river` (Compositor)**: Strictly responsible for KMS/DRM rendering, display outputs, Wayland server, and protocol extensions (`river -c paddy`). It has NO built-in window tiling logic and does NOT provide `riverctl`.
- **`paddy` (Window Manager Client)**: An independent dedicated window manager implementing `river-window-management-v1`. It controls window layouts, tiling policy, window borders, and keybindings. If the WM crashes, client applications remain running.
- **`~/.config/paddy/init`**: The session startup executable. It initializes desktop layout, borders, window rules (`~/.config/paddy/rules`), keybindings (`~/.config/paddy/bindings`), and background services (`~/.config/paddy/autostart`).

---

## 2. Desktop Component Stack

| Component | Software | Role & Philosophy |
| :--- | :--- | :--- |
| **Compositor** | `river` (0.4.8+) | Zig-based, wlroots 0.20, frame-perfect |
| **Window Manager** | `paddy` (AUR `paddy-bin`) | Dedicated Wayland tiling WM client (`dotfiles/.config/paddy/`), dwm-inspired tiling (master-stack), lightweight, low memory |
| **Terminal** | `foot` | Millisecond cold boot, Wayland-native, < 10 MB base memory |
| **Launcher / Menu** | `fuzzel` / `bemenu` | Dynamic stdin/stdout pipe menu, instant launch |
| **Status Bar** | `waybar` (or layer bar) | Pure presentation reading `$XDG_RUNTIME_DIR/state/*.json` |
| **Wallpaper** | `wbg` | Single C binary, presentation-time Wayland background |
| **Notification** | `fnott` | Minimalist notification client |
| **Locker / Idle** | `waylock` + `swayidle` | PAM-based lightweight locker |
| **IME** | `fcitx5` + `rime-wanxiang` | 100% offline Xiaohe Double Pinyin, auto-deployed |

---

## 3. Collector / Display Separation (Unix Philosophy)

To ensure the UI thread never freezes or stutters:
1. **Collectors** (`dotfiles/.local/bin/`): Polling scripts and hardware monitors (ThinkPad fan, Intel GPU frequency, livestream stats, quota tracking) gather data in the background and write standard JSON files atomically to `$XDG_RUNTIME_DIR/state/*.json`.
2. **Display** (`waybar` / panel): Pure presentation. Components only read the JSON state reactively. They never perform heavy compute, blocking I/O, or network polling in the UI thread.

---

## 4. Session Launch (No Display Manager)

The declarative system service
[`arch-seamless-login.service`](../../../../mise/systemd/system/arch-seamless-login.service)
starts the TTY1 graphical session through UWSM, without a display manager or login-shell launch hook:

```ini
ExecStart=/usr/bin/uwsm start -- river -c paddy
```

UWSM owns the graphical session's systemd user units and activation environment.
`dotfiles/.config/paddy/init` calls `uwsm finalize` as part of session initialization.

Application launch and lifecycle changes must follow
[`principles.md` §1.4](../../arch-dev/references/principles.md): independent desktop
applications launch through `uwsm app`, graphical background services follow the
session lifetime, and native systemd/D-Bus services retain their existing owners.
Helpers inherit the application unit. Reload and stop operations use the native
application interface or the correct unit and process target. Missing required
UWSM is an error; direct-launch fallback is forbidden.

The paddy bindings, Fuzzel launch prefix, desktop overlays, and media tools now
call `uwsm app` directly and use native `systemctl --user` lifecycle operations.
Autostart reuses native Waybar and Fcitx5 services and names the
clipboard, idle, and authentication-agent services explicitly. Font/theme
refresh uses native reloads or signals only a service's main process.

The post-dotfiles hook enables native `fnott.service` on `graphical-session.target`.
Its repository-managed drop-in restarts failures immediately. Session
shutdown and explicit service stops do not trigger recovery. Font/theme changes
restart fnott to apply its configuration.

See [`custom-cli.md`](custom-cli.md#session-lifecycle)
for service names, scope usage, diagnostics, and the ownership limitation for
terminals opened before migration. A running session can apply dotfiles and
reload bindings without restarting the compositor. When migrating a legacy
process, verify its exact unit/PID first; never stop `wayland-wm@river.service`
to replace one child application.
