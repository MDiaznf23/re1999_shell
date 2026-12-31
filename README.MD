<div align="center">

<img src="Screenshots/art/header.png" alt="re1999 shell: a desktop styled after the game Reverse: 1999" width="100%">

An Arch Linux rice built with Quickshell, for Hyprland and niri. Its colors follow your wallpaper.

[Showcase](#showcase) · [Desktops](#one-shell-any-wallpaper) · [Inside the shell](#inside-the-shell) · [Install](#installation) · [Usage](#usage) · [Customize](#customize)

</div>

## Showcase

<img src="Screenshots/desktop.png" alt="The re1999 shell desktop with its top bar and left menu" width="100%">

https://github.com/user-attachments/assets/03a23322-6431-4034-ab4f-b54b637c0a22

<img src="Screenshots/art/divider.png" alt="" width="100%">

## One shell, any wallpaper

Change the wallpaper and the bar, panels and popups follow it. Only the hue is taken from the image. The dark edges, cream text and single accent stay the same, so the text stays readable even on a bright wallpaper.

| | |
|:---:|:---:|
| <img width="400" src="Screenshots/desktop-charlotte.png" alt="Desktop with an orange accent"><br>**Charlotte** | <img width="400" src="Screenshots/desktop-name-day.png" alt="Desktop with a blue accent"><br>**Name Day** |
| <img width="400" src="Screenshots/desktop-lorelei.png" alt="Desktop with a teal accent"><br>**Lorelei** | <img width="400" src="Screenshots/desktop-schneider.png" alt="Desktop with a violet accent"><br>**Schneider** |

These are the same theme with different wallpapers. There are no presets to pick.

### More wallpapers

<!-- gallery:start -->

| | | |
|:---:|:---:|:---:|
| <img width="270" src="Screenshots/gallery/37.jpg" alt="Desktop with the 37 wallpaper"><br>**37** | <img width="270" src="Screenshots/gallery/6.jpg" alt="Desktop with the 6 wallpaper"><br>**6** | <img width="270" src="Screenshots/gallery/charon.jpg" alt="Desktop with the Charon wallpaper"><br>**Charon** |
| <img width="270" src="Screenshots/gallery/eternity.jpg" alt="Desktop with the Eternity wallpaper"><br>**Eternity** | <img width="270" src="Screenshots/gallery/getian.jpg" alt="Desktop with the Getian wallpaper"><br>**Getian** | <img width="270" src="Screenshots/gallery/matilda.jpg" alt="Desktop with the Matilda wallpaper"><br>**Matilda** |
| <img width="270" src="Screenshots/gallery/oliver-fog.jpg" alt="Desktop with the Oliver Fog wallpaper"><br>**Oliver Fog** | <img width="270" src="Screenshots/gallery/semmelweis.jpg" alt="Desktop with the Semmelweis wallpaper"><br>**Semmelweis** | <img width="270" src="Screenshots/gallery/background.jpg" alt="Desktop with the Background wallpaper"><br>**Background** |

<!-- gallery:end -->

<img src="Screenshots/art/divider.png" alt="" width="100%">

## Inside the shell

| | |
|:---:|:---:|
| <img width="400" src="Screenshots/launcher.png" alt="App launcher"><br>**App launcher**<br>Search apps, or start a saved session | <img width="400" src="Screenshots/overview.png" alt="Workspace overview"><br>**Workspace overview**<br>Drag windows between workspaces |
| <img width="400" src="Screenshots/control.png" alt="Control panel"><br>**Control**<br>Wifi, Bluetooth, night mode, DND, sliders | <img width="400" src="Screenshots/menu.png" alt="Application menu"><br>**Menu**<br>Every app, sorted by category |
| <img width="400" src="Screenshots/wallpaper.png" alt="Wallpaper picker"><br>**Wallpaper picker**<br>Images, GIFs and videos | <img width="400" src="Screenshots/media.png" alt="Media player"><br>**Media**<br>Cover art, seek bar and player switcher |
| <img width="400" src="Screenshots/power.png" alt="Power menu"><br>**Power menu**<br>Lock, logout, sleep, reboot, shutdown | <img width="400" src="Screenshots/lockscreen.png" alt="Lock screen"><br>**Lock screen**<br>With a video background |

There are also panels for notifications, clipboard history, audio devices and settings.

<img src="Screenshots/art/divider.png" alt="" width="100%">

## Installation

You need a working Arch Linux install and an internet connection.

> [!WARNING]
> The installer copies its configs over `~/.config`. Your current folder is backed up to `~/.config.bak` first, but **each run replaces the previous backup**. Save your own copy before running it a second time.

```bash
git clone https://github.com/MDiaznf23/re1999_shell.git
cd re1999_shell
./install.sh
```

Log out, log back in, then start Hyprland or niri.

<details>
<summary><b>What the installer does</b></summary>

- Installs `yay` if it is missing, then the pacman and AUR packages
- Sets fish as the default shell
- Backs up `~/.config`, then copies the configs
- Copies the wallpapers, cursor theme and fonts
- Registers the theme with the Theme Switcher
- Generates the first color scheme with m3wal
- Enables PipeWire and NetworkManager

</details>

<img src="Screenshots/art/divider.png" alt="" width="100%">

## Usage

### With the mouse

| Click | To |
|---|---|
| Orbit logo, top left | Open Settings |
| A workspace in the top bar | Switch to it |
| List icon, top right | Open Control |
| Power, Files, Media, Menu on the left | Open each one |
| Eye, bottom left | Hide the shell and show only the wallpaper |

The thin bar under the orbit shows how much of the day has passed.

### With the keyboard

| Keys | Action |
|---|---|
| <kbd>Super</kbd> + <kbd>D</kbd> | App launcher |
| <kbd>Super</kbd> + <kbd>Tab</kbd> | Workspace overview |
| <kbd>Super</kbd> + <kbd>Shift</kbd> + <kbd>B</kbd> | Wallpaper picker |
| <kbd>Super</kbd> + <kbd>Shift</kbd> + <kbd>E</kbd> | Power menu |
| <kbd>Super</kbd> + <kbd>L</kbd> | Lock screen |
| <kbd>Super</kbd> + <kbd>Return</kbd> | Terminal |
| <kbd>Super</kbd> + <kbd>B</kbd> | Browser |
| <kbd>Super</kbd> + <kbd>Shift</kbd> + <kbd>F</kbd> | File manager |
| <kbd>Super</kbd> + <kbd>Shift</kbd> + <kbd>Q</kbd> | Close window |
| <kbd>Super</kbd> + <kbd>F</kbd> | Fullscreen |
| <kbd>Super</kbd> + <kbd>V</kbd> | Toggle floating |
| <kbd>Super</kbd> + <kbd>1</kbd> to <kbd>9</kbd> | Go to workspace |
| <kbd>Super</kbd> + <kbd>Shift</kbd> + <kbd>1</kbd> to <kbd>9</kbd> | Move window to workspace |
| <kbd>Print</kbd> | Screenshot |
| <kbd>Super</kbd> + <kbd>Shift</kbd> + <kbd>S</kbd> | Screenshot of an area |

Two shortcuts depend on the compositor:

| Action | Hyprland | niri |
|---|---|---|
| Clipboard history | <kbd>Super</kbd> + <kbd>Shift</kbd> + <kbd>V</kbd> | <kbd>Super</kbd> + <kbd>Ctrl</kbd> + <kbd>V</kbd> |
| Save the current session | <kbd>Super</kbd> + <kbd>Shift</kbd> + <kbd>W</kbd> | Not available |

<details>
<summary><b>Open panels from a script</b></summary>

```bash
qs ipc call launcher toggle
qs ipc call menu toggle
qs ipc call control toggle
qs ipc call media toggle
qs ipc call workspaceoverview toggle
qs ipc call wallpaper toggle
qs ipc call clipboard toggle
qs ipc call snapshotsession toggle   # Hyprland only
qs ipc call powermenu display
qs ipc call lockscreen lock
qs ipc call notifications clearAll
```

</details>

<img src="Screenshots/art/divider.png" alt="" width="100%">

## Customize

**Wallpaper.** Put images, GIFs or videos in `~/Pictures/Wallpapers` and choose one in the wallpaper picker. From a terminal, run `m3wal <file>` or `warnaza <file>`.

**Color engine.** Open Settings → Appearance to switch between `m3wal` and `warnaza`. They read the same wallpaper differently, so try both.

These files are in `~/.config/quickshell`:

| To change | Edit |
|---|---|
| Edge shadow and text tint | `scrimStrength` and `inkTint` in `services/DeskTheme.qml` |
| Weather location (default: Jakarta) | `CITY`, `LAT` and `LON` in `scripts/weather.py` |
| Lock screen video | Replace `bg.mp4` |
| Saved sessions | `config/sessions.json` |

<img src="Screenshots/art/divider.png" alt="" width="100%">

## Built with

| | |
|---|---|
| Compositor | [Hyprland](https://hypr.land) or [niri](https://github.com/YaLTeR/niri) |
| Shell | [Quickshell](https://quickshell.org) |
| Color engines | m3wal, warnaza |
| Wallpaper | awww, mpvpaper |
| Terminal and shell | Kitty, fish |
| File manager | Dolphin |
| Audio | PipeWire |
| Fonts | Playfair Display, Josefin Sans, Cinzel |

<details>
<summary><b>Repository layout</b></summary>

```
.config/       configs
  quickshell/  the shell itself
  hypr/        Hyprland
  niri/        niri
  m3-colors/   m3wal templates and hooks
  warnaza/     warnaza templates and hooks
.icons/        cursor theme
Fonts/         extra fonts
Screenshots/   images used in this README
Wallpapers/    included wallpapers
```

</details>

## Credits

This is an unofficial fan project and is not affiliated with Bluepoch. Reverse: 1999 and its artwork, including the wallpapers shown here, belong to their respective owners.
