# Portage

[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)
![macOS 26.5+](https://img.shields.io/badge/macOS-26.5%2B-blue)
![Swift 6](https://img.shields.io/badge/Swift-6-orange)

Switch monitor inputs from your menu bar.

## Why Portage?

Physical KVM switches are bulky, expensive, and limited to the ports they ship with. Existing DDC tools let you talk to your monitors, but they stop at raw commands — no presets, no hotkeys, no scripting. Portage gives you one-click input switching for any DDC-capable display, with presets for multi-monitor setups and full automation through Siri Shortcuts, AppleScript, and URL schemes.

## Features

- Menu bar icon for quick access
- Floating panel with presets and per-monitor input chips
- Presets — named multi-monitor input configurations, activated in parallel
- Global hotkeys for presets and panel toggle
- DDC-CI input switching with manufacturer-specific mappings (MSI, BenQ, Dell, LG)
- Custom input labels per monitor
- URL scheme automation (`portage://`)
- AppleScript support
- Siri Shortcuts integration

## Installation

### Requirements

- macOS 26.5 or later
- Xcode 26 or later

### Build from Source

```sh
git clone https://github.com/eve0415/Portage.git
cd Portage
open Portage.xcodeproj
```

Build and run in Xcode (`⌘R`).

## Usage

Launch Portage and it appears as an icon in your menu bar. Click it to see connected monitors and switch inputs. For a richer UI, use the floating panel (toggle via the global hotkey or the menu bar).

To set up presets, open Settings and create named configurations that map each monitor to a specific input. Assign a hotkey to switch your entire desk in one keystroke.

## Automation

Portage supports three automation interfaces. Monitors can be referenced by display name.

### URL Scheme

Open these URLs from Terminal, scripts, or other apps:

| Action | URL |
|--------|-----|
| Activate preset by name | `portage://activate-preset?name=Work` |
| Activate preset by ID | `portage://activate-preset?id=<UUID>` |
| Switch monitor input | `portage://switch-input?monitor=Dell+U2723QE&input=HDMI-1` |
| List monitors | `portage://list-monitors` |
| List presets | `portage://list-presets` |

```sh
open "portage://activate-preset?name=Work"
open "portage://switch-input?monitor=Dell+U2723QE&input=DisplayPort-1"
```

### AppleScript

```applescript
-- Activate a preset
tell application "Portage"
    activate preset "Work"
end tell

-- Switch a monitor's input
tell application "Portage"
    switch input "Dell U2723QE" to "HDMI-1"
end tell

-- List connected monitors
tell application "Portage"
    list monitors
end tell

-- Get current input for a monitor
tell application "Portage"
    get monitor input "Dell U2723QE"
end tell
```

### Siri Shortcuts

Portage provides the following intents for use in the Shortcuts app:

| Intent | Description |
|--------|-------------|
| Activate Preset | Switch monitors to a saved preset configuration |
| Set Monitor Input | Switch a specific monitor to a given input source |
| Get Monitor Input | Get the current input source for a specific monitor |
| List Monitors | List all connected monitors and their current inputs |
| List Presets | List all saved presets |

## License

[MIT](LICENSE)
