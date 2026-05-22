# hypr-os-custom

A custom Hyprland-based desktop OS built on Arch Linux with AGS (Aylur's GTK Shell), daemons, themes, and setup orchestration.

## Quick Start

```bash
git clone https://github.com/your-username/hypr-os-custom.git ~/hypr-os-custom
bash ~/hypr-os-custom/install.sh
reboot
```

## Structure

```
hypr-os-custom/
├── configs/          # Hyprland, AGS, kitty, fish, rofi, swaync, GTK
│   ├── hypr/         # keybinds, monitors, animations, gestures, input, hypridle, hyprlock
│   └── ags/          # AGS shell: widgets/ (14), services/ (15), config.js, main.scss
├── scripts/          # 29 bash scripts (modes, screenshot, record, ocr, clipboard, wallpaper, etc.)
│   └── setup/        # Install/setup scripts (symlinks, fonts, grub, sddm, services, permissions)
├── daemons/          # 5 Python daemons (logic, mode, clipboard, activity, brightness)
├── themes/           # dark/, light/, dynamic/{dawn,day,dusk,night}
├── assets/           # Placeholder dirs for grub/ and login/ theme assets
├── cache/            # Generated data (clipboard, wallpapers, app_usage)
├── state/            # Runtime state (current_mode, current_theme, etc.)
├── logs/             # logic.log, shell.log, install.log, update.log
└── packages/         # pacman.txt, aur.txt, pip.txt
```

## Key Features

- **Hyprland** — Tiling WM with gestures (hyprgrass), animations, hypridle/hyprlock
- **AGS Shell** — Topbar, dashboard, calendar, quicksettings, clipboard, media, workspace, dock, powermenu, overview, launcher, emoji, recording, notifications
- **Daemons** — Mode switching, clipboard persistence (DBus), activity indicators, auto-brightness
- **Scripts** — Screenshot (grimblast), recording (wf-recorder), OCR (tesseract), clipboard (cliphist), modes (study/coding/gaming/battery/presentation)
- **Themes** — Dark (Catppuccin Mocha), Light (Latte), dynamic time-based
- **Shell** — fish + starship + kitty (3 themes)

## Keybinds

| Key | Action |
|-----|--------|
| `SUPER+Return` | Terminal (kitty) |
| `SUPER+D` | App launcher (rofi) |
| `SUPER+Space` | Combi search |
| `SUPER+C` | Clipboard history |
| `SUPER+SHIFT+C` | Clear clipboard |
| `SUPER+SHIFT+K` | Coding mode |
| `SUPER+SHIFT+M` | Presentation mode |
| `SUPER+SHIFT+S` | Study mode |
| `SUPER+SHIFT+B` | Battery mode |
| `SUPER+SHIFT+G` | Gaming mode |
| `SUPER+N` | Toggle notifications |
| `SUPER+Print` | Screenshot menu |
| `SUPER+SHIFT+Print` | Recording menu |
| `SUPER+L` | Lock screen |
| `SUPER+Escape` | Power menu |
| `SUPER+Q` | Kill window |
| `SUPER+F` | Fullscreen |
| `SUPER+V` | Toggle float |

## Modes

- **Study** — Disables screen idle, enables VFR
- **Coding** — Night-light 3500K, dark theme
- **Gaming** — Performance governor, no idle, disables VFR
- **Battery** — Powersave governor, kills heavy apps, 40% brightness
- **Presentation** — DND enabled, no idle

## Requirements

- Arch Linux (x86_64)
- Hyprland
- yay (AUR helper)
- NVIDIA users: see NVIDIA setup notes

## Post-Install

```bash
# Place GRUB splash images
cp my-splash.png ~/hypr-os-custom/assets/grub/
bash ~/hypr-os-custom/scripts/setup/grub/install.sh

# Place SDDM login background
cp my-wallpaper.png ~/hypr-os-custom/assets/login/
bash ~/hypr-os-custom/scripts/setup/sddm/install.sh
```
