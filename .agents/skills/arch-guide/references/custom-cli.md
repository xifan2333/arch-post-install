# Desktop custom commands

All 19 repository-owned desktop commands use the `custom-` namespace:
`custom-audio`, `custom-bluetooth`, `custom-camera`, `custom-captions`,
`custom-capture`, `custom-clipboard`, `custom-danmaku`, `custom-font`,
`custom-hardware`, `custom-i18n`, `custom-keystrokes`, `custom-ocr`,
`custom-power`, `custom-record`, `custom-theme`,
`custom-title`, `custom-wallhaven`, `custom-wallpaper`, and `custom-wifi`.
Use `--help` for their command syntax. Legacy executable and desktop-entry
names have been removed. Captions uses Python; the other 18 commands
use Bash.

Commands use their declared tools. They do not try alternative executables,
state directories, translation dictionaries, privilege helpers, or fabricated
values when an operation fails. Standard XDG defaults and font glyph matching
remain supported.

| Exit | Meaning |
| --- | --- |
| 0 | Success, user cancellation, or a genuinely empty list |
| 1 | Operational failure |
| 2 | Invalid arguments |
| 127 | Missing dependency |
| 130 | Interrupted by SIGINT |

Diagnostics go to stderr; stdout contains results. Fuzzel cancellation does
not execute the first row or create persistent directories. `--help` needs the
translation client and jq, but no desktop backend. `custom-i18n --help` needs
neither a dictionary nor jq.

## Connectivity, themes, and media

- `custom-bluetooth` and `custom-wifi` default to their menus. Explicit `list` and
  `status` are read-only; device names remain escaped TSV data, and menu indices
  select backend IDs without parsing localized labels. Bluetooth discovery and
  pairing occur only after a selection; cancelling does not power the adapter.
- `custom-theme list` prints unadorned theme names; `current` prints the selected
  name or nothing when uninitialized. `set <name>` (also `<name>`) and `refresh`
  validate all palette tokens before replacing rendered files. Selection lives
  in `theme/current.name`, with palette outputs under the same XDG state directory.
  If the stored theme is removed, explicitly choose a replacement with `set <name>`
  before rerunning bootstrap; a failed refresh does not change the selection.
  Theme refresh preserves existing GTK font settings and uses native reloads or
  signals to service main processes. WM colors refresh only when the native paddy
  status query confirms that its IPC endpoint is available. No application is
  restarted for a theme change.
- `custom-record` runs one session at a time. `start record` records locally,
  `start stream` uses the configured destination and `start both` adds a local
  recording to an RTMP or RTMPS stream.
  `config` opens the stream editor and `config clear` clears its history.
  Existing `livestream/history.tsv` profiles remain in XDG state, with empty
  fields preserved and writes replaced atomically at mode 0600. Querying or
  cancelling an empty editor does not create this state.
- `custom-danmaku` defaults to `status`. `start` reuses the labelled Herdr workspace
  or creates its two panes. It checks the native Herdr API first, reusing an
  existing instance even when it was opened outside `custom-danmaku.service`.
  Only when the API is unavailable does it start or await a managed Herdr terminal.
  Failed setup closes only that newly created workspace.
  `stop` closes the workspace, preserving unrelated workspaces and the Herdr client.
- `custom-camera` defaults to `status`. `list` emits JSON camera records;
  `start [device]` selects the specified device or the highest-ranked supported
  capture mode. Only `select` opens a picker. A repeated `start` preserves the
  running window; cancelling `select` does too.
- `custom-captions` defaults to `status`; `start` checks the configured command ASR
  provider and required audio/HUD tools before launching the service. Its internal
  `run` command requires ownership by `custom-captions.service`. Audio, provider,
  D-Bus, and HUD failures reach the service exit status. Existing `ARCH_CAPTIONS_*`
  tuning variables remain supported; invalid values are rejected on startup.

Recording and streaming share `custom-record.service`; the title service is
`custom-title.service`. Before applying the migration, stop the previous
recording/streaming services (including `custom-stream.service`). The
post-dotfiles hook refuses active units before retiring repository-owned
legacy links. It also supports the earlier command rename and moves existing
`custom-stream-title` title history to `custom-title` once, refuses to overwrite
an existing destination, and removes obsolete command/desktop links only when
they point into this repository. Stream target history remains in `livestream`.

## State and configuration

- Title history: `${XDG_STATE_HOME:-$HOME/.local/state}/custom-title/history.txt`.
  `get` is empty when history is absent; `start` then fails. Only `edit` opens
  the title editor. `clear` hides the overlay and clears its history. `history`
  prints recent title history.
- Font authority: `${XDG_STATE_HOME:-$HOME/.local/state}/font/fonts.conf`.
  `custom-font init "JetBrainsMono Nerd Font" "Sarasa Mono SC"` initializes
  missing state, preserves an existing selected pair, and regenerates
  `fuzzel.ini`, `ftty.toml`, `fnott.ini`, `fcitx5.conf`, `waybar.css`, `wayhud.css`,
  `qt5ct.conf`, `qt6ct.conf`, and `qt.qss`. Malformed authority is
  an error. These consumers use mono first and CJK for missing glyphs. Fontconfig
  generic families (`monospace`, `sans-serif`, `serif`, `system-ui`, and `ui-*`)
  share the same selection, including the lock screen, HUDs, IME, Satty, and
  qutebrowser UI. Both `init` and `set` synchronize GTK desktop defaults via
  GSettings (requires a user D-Bus session) and generate Qt's native configuration.
  Waybar watches the generated CSS;
  `set` refreshes ftty and Fcitx5 in process and restarts fnott when running.
  Fuzzel reads the new pair when a menu opens.
  Wayhud 0.1.3+ watches separate theme and font CSS layers for keys, titles, and
  captions, preserving its process, layer surface, current text, and display timer.
  Instances started with older wayhud versions need a one-time reopen after upgrading.
  App-specific or
  website-specific fonts take precedence over generic defaults. Omitting CJK
  in `set` keeps the stored CJK selection.
- I18n dictionaries: `${XDG_CONFIG_HOME:-$HOME/.config}/i18n/{en-us,zh-cn}.json`.
  Chinese locales use zh-cn, English/C/POSIX use en-us. Other locales and missing
  dictionaries or keys are errors.
- Wallpapers, screenshots, and recordings are permanent user media, stored under
  XDG Pictures/Videos directories. Setting a wallpaper persists its active file path
  to `${XDG_STATE_HOME:-$HOME/.local/state}/wallpaper/current`. `custom-wallpaper current`
  reads the managed wallpaper service's MainPID arguments, preserving spaces; no running
  image yields empty output, and conflicting images yield an error. `custom-wallpaper init`
  restores the persisted wallpaper path if valid on disk, falling back to a random pixel-art
  image from Wallhaven (exact tag `id:2321`, SFW, at least 1920×1080) when uninitialized.
  Session startup invokes `custom-wallpaper init`. `custom-wallpaper random` and the menu's
  random action fetch and apply a random pixel-art image from Wallhaven. Network, download,
  or empty-result failures report an error and leave the current wallpaper in
  place; local images are not used as a fallback.

Fontconfig, Fuzzel, ftty, and Waybar configuration sources are `.tera` files in the
repository. Mise renders regular configuration files with absolute state paths.
After changing `XDG_STATE_HOME`, reapply dotfiles. Edit the `.tera` source rather
than the rendered target. The whole-tree mapping excludes template sources.
Fnott merges the generated `theme/fnott.ini` from `themed/fnott.ini.tpl` with the
active typography fragment in `font/fnott.ini` (11pt summary and 10pt body) to produce `${XDG_CONFIG_HOME:-$HOME/.config}/fnott/fnott.ini`.
Switching themes or fonts updates the unified configuration and restarts fnott.

Qt uses `QT_QPA_PLATFORMTHEME=qt5ct` (required packages: `qt5ct` and `qt6ct`).
The Qt 6 plugin also registers this key, so both versions follow the same setting,
including Qt 5 applications such as WPS. Both plugins have native
configuration-directory watchers that reload settings after a three-second debounce;
there is no font daemon or process restart. `custom-font` combines the repository's
`qt6ct/qt6ct.conf.template` with the selected mono font and generates a QSS font
family list for Qt Widgets' CJK fallback. QFont's INI serialization only preserves
one family, which is why the fallback list is a separate QSS fragment. The config
symlink is replaced atomically on each synchronization so the directory watcher
sees the event even though the generated files live under font state.

Qt's Fusion style uses the semantic desktop palette generated from
`themed/qt-colors.conf.tpl`. `custom-theme` replaces the `qt5ct/colors.conf` and `qt6ct/colors.conf` symlinks
after rendering the palette, triggering the same watcher without changing fonts.
Icons remain Adwaita and native dialogs use GTK. Changing the platform plugin
requires existing Qt processes to be opened once with the new environment;
subsequent mono-font and palette changes update them in process. Apps with their
own explicit fonts, stylesheets, or bundled Qt plugins may override these defaults.

Known Qt 6.11 limitation: changing only the CJK fallback can update the reported
font list while retaining the old glyph engine in an existing process. This is
tracked in [#362](https://github.com/xifan2333/arch-post-install/issues/362), separately
from configuration delivery. Do not work around it by restarting applications
from `custom-font`, inventing font names, or changing font sizes.

Fcitx5's non-font UI settings come from `fcitx5/classicui.conf.template` in the
repository. `custom-font init` and `set` append explicit primary/fallback font
families for candidates, menus, and tray text to the generated `font/fcitx5.conf`
and link `fcitx5/conf/classicui.conf` to it. The existing targeted D-Bus reload
then updates classicui without relying on cached generic-family matches.
Edit the repository template for non-font UI settings; GUI changes to the
generated file are replaced by the next font synchronization.

Apply the current dotfiles and initialize missing font state:

```bash
mise bootstrap dotfiles apply --yes
custom-font init "JetBrainsMono Nerd Font" "Sarasa Mono SC"
```

Mise removes only obsolete links recorded as managed by its whole-tree mapping.

## Session lifecycle

Desktop entrypoints call `uwsm app -t service -- command ...` directly.
Fuzzel resolves desktop entries before invoking its UWSM launch prefix.
Background components add `-s b`, a fixed `-u <unit>`, and
`-p PartOf=graphical-session.target`. Existing tools query their own unit with
`systemctl --user show` and stop it with `systemctl --user stop`.

`uwsm app -t scope -- command ...` waits for the application and preserves its
standard streams. Capture previews/editors and the lock screen use scopes so
image cleanup and swayidle's blocking lock invocation retain their ordering.
Use UWSM and systemctl at these call sites; no shared session wrapper is needed.
See [the lifecycle rules](../../arch-dev/references/principles.md#14-desktop-application-lifecycle-uwsm--systemd).

Waybar, fnott, and Fcitx5 reuse their native services. Bootstrap enables fnott
on `graphical-session.target`; its drop-in restarts failures immediately. Font/theme changes use
Waybar's `reload_style_on_change` to watch imported CSS, preserving bars and
module processes. Fnott applies font/theme changes through a service restart.
The generated `app-org.fcitx.Fcitx5@autostart.service` gets an `ExecReload`
drop-in calling D-Bus `ReloadAddonConfig("classicui")` with service activation
disabled. Fcitx5's global `ReloadConfig` does not reload classicui appearance;
its D-Bus `Restart` restarts the process and must not be used for appearance
changes. Font/theme refresh restarts fnott, reloads Fcitx5, and signals managed
ftty main processes, preserving terminal shells and jobs. Existing terminals
launched before migration retain their original ownership until closed; open a
new terminal to use managed font reload.

When adopting this configuration in a running session, run
`systemctl --user daemon-reload` to load the Fcitx5 drop-in and reload Waybar's
configuration once with `systemctl --user reload waybar.service` to enable CSS
watching. Subsequent font/theme changes only update its styles.

| Component | User service |
| --- | --- |
| Launcher | `custom-launcher.service` |
| Polkit / idle | `custom-polkit.service` / `custom-idle.service` |
| Clipboard watchers | `custom-clipboard-text.service` / `custom-clipboard-image.service` |
| Keys / title HUD | `custom-keystrokes.service` / `custom-title.service` |
| Camera / captions | `custom-camera.service` / `custom-captions.service` |
| Recording or live stream | `custom-record.service` |
| Herdr terminal | `custom-danmaku.service` |
| Wallpaper request / renderer | `custom-wallpaper-fetch.service` / `custom-wallpaper-<number>-<number>.service` |

Caption workers and Herdr pane commands inherit their parent's unit. Status,
stop, and reload use service state, with no PID files or process-name discovery.
Inspect logs with `journalctl --user -u <unit>`. Streaming uses SIGINT on stop,
retains failed units, and restores hardware settings through `ExecStopPost`,
including after encoder or setup failure. Wallpaper replacement serializes launches and stops only old
renderer services after the new renderer starts. Session logout uses `uwsm stop`.

## Image streams

Screenshot commands accept `-o <path>`, `-o -`, or the shorthand `-`.
An image sent to stdout does not also modify the clipboard or create a screenshot
directory. Saved screenshots print their path and copy the completed image.

`custom-wallhaven download` streams image bytes when stdout is redirected;
`-o <path>` explicitly saves a file and prints that path. `menu` and
`random <query>` always save the selected image and print its path, even when
stdout is redirected. `random` uses Wallhaven's random sorting and fails when
no images match. A failed download leaves an existing target untouched.

```bash
custom-capture full -o - | custom-ocr -
custom-wallhaven download 852109 -o "$XDG_PICTURES_DIR/wallpapers/example.jpg"
custom-wallhaven download 852109 -o - | custom-wallpaper set --image-stdin
printf '%s\n' /path/to/image.png | custom-wallpaper set -
```

`custom-wallpaper set -` consumes path/URL lines;
`set --image-stdin` consumes image bytes. Wallpaper launch uses UWSM. Image
validation and a successful new launch precede stopping the previous swaybg.

## Recording

`custom-record` defaults to read-only `status`. The idle menu offers Start
Recording, Start Streaming, Stream and Record, and Stream Configuration.
While running it shows the current Stop action and Stream Configuration. Both menus use
Nerd Font glyphs and selecting a row dispatches its numeric index.

`start [record|stream]` defaults to local recording. `full` aliases `start record`.
Local recordings use GPU Screen Recorder at 60 fps, full range and QP 10 in MP4.
Streaming uses GPU H.264 at 30 fps CFR with a two-second keyframe interval.
All modes mix default playback and microphone audio into one track. Muting
the default microphone silences its contribution.

`custom-record start both` sends one encode to RTMP(S) and a timestamped
`livestream-*.mkv` with the same video quality and mixed audio. The local
file continues through network reconnects. Use `custom-record stop` or
`custom-record toggle both` to finish both outputs. Start the combined
session from idle. A running stream cannot gain a file output mid-session.

File-producing commands print the path under `screenrecords` in the XDG
Videos directory. An explicit `XDG_VIDEOS_DIR` overrides `xdg-user-dir VIDEOS`.
The fallback is `$HOME/Videos`. A stream-only start creates no file.

- RTMP and RTMPS use `wlrec` on the default output with native reconnection
  and no forced color matrix. Choose a fixed QP in `custom-record config`.
  The default is QP 27. Motion can raise bitrate substantially.
  Audio defaults to AAC at 128 kbps.
- SRT retains GPU Screen Recorder in CBR mode and FFmpeg remuxing via a
  private MKV FIFO. Only CBR choices appear for SRT.
- Each saved profile stores the server, key, video setting and audio kbps.
  The video field holds `qp=27` (or another selected QP) for RTMP(S) and
  numeric kbps for SRT. Older numeric RTMP(S) profiles use their fifth-field
  QP when positive and default to QP 27 when absent or zero. Editing saves
  the current row in the new format and preserves other history entries.
  Starting a stream leaves the profile unchanged.

One transient `custom-record.service` owns the active mode. For RTMP, the
service reads the profile and runs `wlrec` as its main process. Its ticker
uses `ss` to report `live` while the recorder has an established TCP connection
and `reconnecting` otherwise. Verify stream acceptance on the platform itself.
Treat recorder arguments as sensitive because they include the destination.

Starts and stops share a runtime lock. Duplicate starts fail. The service
uses SIGINT for graceful stop. Streaming allows forced termination after
15 seconds. Local recording disables SIGKILL. The service runtime directory
holds the reconnect marker and any SRT FIFO until cleanup.

An explicit `toggle record`, `toggle stream` or `toggle both` refuses to
interrupt a different mode. An unqualified `toggle` stops the active mode. Stop before switching
modes. Super+G and Super+Shift+G toggle their respective modes. Super+Ctrl+G
and Waybar right-click open the shared menu.

Status and duration use the unit's state, `CUSTOM_RECORD_MODE` environment entry,
and the service MainPID. Waybar's `custom/screenrecord` module executes
`custom-record status waybar` and updates on demand via native `signal: 8`
(`RTMIN+8`), distinguishing `recording` from `live`. While idle, stopped, or
failed, no background daemon or watcher process runs (zero persistent memory,
zero CPU). While either mode is active, a service-bound ticker pulses `RTMIN+8`
to `waybar.service` once per second so Waybar updates the elapsed `MM:SS`
reactively. Starting Waybar during an active session reads the current elapsed
time on its initial query. The JSON `elapsed` field contains seconds; `status
[text|waybar]` remains a one-shot query. Stream-only native service hooks boost
hardware, start danmaku, and restore/close them after stop or failure. These
internal hooks reject execution outside the owning service's cgroup.

Failed units trigger an explicit desktop notification via `notify-send`. Text
status exits 1 for a failed unit; Waybar status (`waybar` or `--waybar`)
returns clean `class=idle` JSON when stopped or failed so the module remains an
interactive launcher without displaying stuck error states. Status-query or
JSON-generation errors still fail. Inspect
`journalctl --user -u custom-record.service`. Any `start`, `full`, or `toggle`
invocation automatically self-heals by resetting a previous failure before
launching the new session. Cancelling the menu preserves the service and
configuration state.

## Verification

```bash
mise run check:plan
mise run check:changed
mise run lint
```

CI runs the repository linters. Validate runtime behavior with checks appropriate
to the changed command.

## Performance and cooling

Right-click the Waybar battery to open `custom-hardware menu`. The first level
shows the current power profile, fan setting, and GPU frequency limits. Each
category opens an enum picker with an aligned current marker and a Back item.
Selection applies immediately, reads back the setting, notifies, and closes the
menu. Esc exits without changing anything. State is queried when opening a menu;
there is no background collector or polling.

- `custom-hardware profile [status|list|set <name>|menu]` uses the installed
  power-profiles-daemon. Names are `performance`, `balanced`, and `power-saver`;
  only supported profiles appear. Status emits the current name; list emits
  profile/active-marker TSV (`*` or `-`); set emits the confirmed name. Queries
  do not activate the daemon, and direct commands do not open authorization UI.
- `custom-hardware fan menu` offers Automatic, levels 1–7, and Full speed. Full
  speed is the ThinkPad disengaged mode, distinct from level 7. Direct fan
  commands, including level 0, retain their existing interface.
- `custom-hardware gpu menu` controls the minimum frequency, allowing the driver
  to scale upward with load. Five candidates span the hardware minimum to the
  smaller of the hardware maximum and current maximum limit, rounded to the
  named 50 MHz menu grid. Endpoints are preserved and duplicates removed. The
  lowest preset is Automatic. The current 650–1300 MHz range yields 650, 800,
  1000, 1150, and 1300 MHz. The prompt and notification use actual readback values;
  an externally selected value outside the presets has no selected row.

Streaming retains its existing ownership: startup boosts fan/GPU, manual menu
changes remain possible during streaming, and stop/failure restores auto. The
menu stores no last-selected profile or hardware state. All existing direct
fan/GPU commands and the default read-only hardware overview remain available.
