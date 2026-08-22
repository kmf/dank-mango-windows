# Mango Windows for DankMaterialShell

A [DankMaterialShell](https://github.com/AvengeMedia/DankMaterialShell) launcher plugin that lists open [MangoWC](https://github.com/DreamMaoMao/mangowc) windows and focuses the selected window.

This is a MangoWC port of [DankNiriWindows](https://github.com/rochacbruno/DankNiriWindows).

## Features

- Lists MangoWC clients using DMS's live `MangoService` state
- Searches by application ID, title, tag, output, or window state
- Focuses windows on other tags or outputs through Mango's `focusid` IPC dispatcher
- Restores minimized clients through MangoWC's normal activation behavior
- Shows desktop-entry icons when available
- Sorts the focused window first, followed by output position, tag, and title
- Configurable launcher trigger (`!` by default), including an always-active mode

## Requirements

- MangoWC with JSON IPC support (`get/watch all-clients` and `dispatch focusid`)
- DankMaterialShell 1.5.1 or newer

## Installation

### Manual installation

Clone this repository into the DMS plugin directory:

```bash
mkdir -p ~/.config/DankMaterialShell/plugins
git clone https://github.com/kmf/dank-mango-windows \
  ~/.config/DankMaterialShell/plugins/mangoWindows
```

Until this plugin is listed in the DMS registry, manual installation is required.

Then open **DMS Settings → Plugins**, scan for plugins if necessary, and enable **Mango Windows**.

For local development, symlink this checkout instead:

```bash
ln -s "$PWD" ~/.config/DankMaterialShell/plugins/mangoWindows
```

## Usage

1. Open the DMS launcher.
2. Type `!` to list all windows or add a search term, such as `!firefox`, `!Tag 2`, or `!HDMI-A-1`.
3. Select a result and press Enter.

The trigger can be changed or disabled under **DMS Settings → Plugins → Mango Windows**.

### Optional MangoWC keybinding

Add a binding to `~/.config/mango/config.conf` to open the launcher directly in window-switching mode:

```ini
bind=ALT,Tab,spawn,dms ipc call spotlight openQuery !
```

Reload MangoWC after changing its configuration. If `Alt+Tab` is already bound, remove or replace the existing binding first.

## How it works

DMS's `MangoService` watches MangoWC's `all-clients` and `all-monitors` JSON IPC streams. The plugin builds launcher results from `MangoService.windows`, then focuses the selected client with:

```text
dispatch focusid client,<window-id>
```

MangoWC handles switching to the client's tag and output as part of client activation.

## Settings

DMS stores settings in `~/.config/DankMaterialShell/plugin_settings.json` under the `mangoWindows` key:

```json
{
  "pluginSettings": {
    "mangoWindows": {
      "trigger": "!",
      "noTrigger": false
    }
  }
}
```

## Troubleshooting

### No windows appear

- Confirm the session is running MangoWC and `MANGO_INSTANCE_SIGNATURE` is set.
- Confirm `mmsg get all-clients` returns a `clients` array.
- Confirm DMS detects MangoWC in its compositor settings or logs.
- Ensure DMS is version 1.5.1 or newer.

### Selecting a window does nothing

Check that your MangoWC build supports:

```bash
mmsg dispatch focusid client,<id>
```

Use a client ID reported by `mmsg get all-clients`.

## License and attribution

Licensed under the GNU Affero General Public License v3.0, matching the upstream DankNiriWindows project. This project is a modified port; the MangoWC integration and documentation differ from the original Niri implementation.
