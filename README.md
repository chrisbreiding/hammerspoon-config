# Hammerspoon Configuration

Personal [Hammerspoon](https://www.hammerspoon.org/) configuration providing window arrangement management, keyboard shortcuts, and camera/light automation.

## Features

### Window Arrangement

Uses the `ArrangeDesktop` spoon to save and restore window arrangements.

- **Record a new arrangement** (`Cmd+Alt+Ctrl+R`) — Records and saves the position of current windows.
- **Apply a saved arrangement** (`Cmd+Alt+Ctrl+D`) — Opens a chooser with all saved arrangements. Selecting one repositions windows to match.

### Shortcuts Viewer

- **Show shortcuts** (`Cmd+Alt+Ctrl+H`) — Opens a chooser listing all configured Hammerspoon shortcuts. Selecting a shortcut runs its action.

### Auto-Reload

Uses the `ReloadConfiguration` spoon to watch for file changes in `~/.hammerspoon/`. The Hammerspoon config reloads automatically whenever watched files are modified.

### Camera + Light Automation

When enabled, this watches all connected cameras and automatically toggles any connected [Litra](https://www.logitech.com/en-us/products/lighting/litra-glow.946-000001.html) light on/off based on whether any camera is in use.

This feature requires the [`litra` CLI](https://github.com/timrogers/litra-rs) to be installed. It needs to be enabled via the local configuration (see below).

## Configuration

Some features are conditional based on the local machine's capabilities. Configuration is managed through a `config.json` file in the Hammerspoon directory (`~/.hammerspoon/config.json`).

**`config.json` is not committed to the repo** since it contains settings specific to each computer.

To get started, copy the example config:

```sh
cp config.example.json config.json
```

Then edit `config.json` to match your setup:

```json
{
  "supportsCameraLightAutomation": true
}
```

### Options

| Key | Type | Description |
|-----|------|-------------|
| `supportsCameraLightAutomation` | `boolean` | Set to `true` to enable automatic Litra light toggling when a camera is in use. Requires the [`litra` CLI](https://github.com/timrogers/litra-rs). |
