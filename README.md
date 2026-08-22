# jozet-dotfiles

My Hyprland setup: a custom panel/status bar built with **Quickshell**, backed by a Qt6/C++ plugin that reads real-time system status (network, Bluetooth, volume, battery, temperature, CPU/RAM).

## Preview

Aquí puedes ver algunos componentes de la interfaz construidos con Quickshell:

| | | |
|:---:|:---:|:---:|
| ![App Launcher](assets/AppLauncher.png) | ![Clipboard](assets/Clipboard.png) | ![Clock Popup](assets/ClockPopup.png) |
| *App Launcher* | *Clipboard* | *Clock* |
| ![Lock Screen](assets/LockScreen.png) | ![Media Popup](assets/MediaPopup.png) | ![Settings](assets/Settings.png) |
| *Lock Screen* | *Media* | *Settings* |
| ![Temp Monitor](assets/TempMonitor.png) | ![Today](assets/TodayPopup.png) | ![Wallpapers](assets/WallpapersPopup.png) |
| *Temp Monitor* | *Today* | *Wallpapers* |
| ![Workspaces](assets/WorkspacesPopup.png) | ![Special Workspaces](assets/SpecialWorkspaces.png) | ![Settings 2](assets/Settings2.png) |
| *Workspaces* | *Special WS* | *Settings Alt* |

## Stack

- **Hyprland** (0.55+, native Lua config)
- **Quickshell** — the panel, in QML
- **Qt6 / C++** — `Jozet.System` plugin that exposes system state to QML via D-Bus, `/sys`, `/proc`, and calls to tools like `nmcli`, `pactl`, and `playerctl`
- **kitty**, **neovim**, **awww** (wallpapers)

## Structure

```
.
├── backend/                   # Plugin Qt6/C++ (JozetPlugin, URI Jozet.System)
│   ├── CMakeLists.txt
│   └── System/
│       ├── SystemManager.{h,cpp}      # Exposed QML properties
│       └── Readers/                   # Readers for each functions and sensor
│           ├── CpuReader, RamReader, DiskReader, TempReader
│           ├── NetworkReader, BluetoothReader, VolumeReader, ...
├── .config/
│   ├── hypr/                  # Hyprland config (Lua)
│   ├── quickshell/            # Panel (QML)
│   │   ├── LockScreen.qml     # QML app that simulates the lock screen
│   │   ├── Main.qml           # Principal window of top panel 
│   │   ├── BottomHoverZone.qml     # Principal window of bottom panel
│   │   ├── shell.qml          # Principal root container of the shell
│   │   ├── Islands/           # Main islands visible at the top and bottom of the panel
│   │   ├── Modules/           # QML code sections belonging to popups or general objects
│   │   ├── Popups/            # Pop-up menus for the various buttons on the panels
│   │   ├── Components/        # General objects reused in the app
│   │   └── Settings/          # Popup of rice settings 
│   └── kitty/
├── home/.zshrc
├── update.sh                  # Bash script for updates  
└── install.sh                 # Installer
```

## Instalation

Requires Arch Linux (or a derivative).

```bash
git clone https://github.com/JOZET7285/jozet-dotfiles.git
cd jozet-dotfiles
./install.sh
```

The script:
1. Installs dependencies (Hyprland, Quickshell, Qt6, network/audio/Bluetooth tools, etc.)
2. Symlinks the configs to `~/.config/*` (with automatic backups of any existing files).
3. Compile the Qt plugin  (`backend/build`)
4. Adjust the plugin path in the Hyprland configuration.
5. Enable the necessary services (PipeWire, NetworkManager, Bluetooth)

When finished, log out and enter Hyprland from your display manager.

## Backend development

```bash
cmake -S backend -B backend/build
cmake --build backend/build -j$(nproc)
```

The QML module is generated in `backend/build/Jozet/System`. Quickshell finds it via `QML2_IMPORT_PATH` (configured in `.config/hypr/lua/inicializar.lua`).

## State

A personal project currently under active development. There are known bugs and unfinished features—don't treat it as a "production-ready" dotfile setup just yet.

## License

This project is licensed under the MIT License. See the LICENSE file for details.
