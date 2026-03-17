# AudioRelay for Noctalia Shell

A [Noctalia Shell](https://github.com/noctalia-dev/noctalia-shell) plugin to monitor and control [AudioRelay](https://audiorelay.net) from your desktop bar.

![preview](./preview.png)

## Features

- **Bar widget** — Shows AudioRelay status (stopped, idle, or connected device name)
- **Panel** — Displays connection details, audio stream source/output, and device IP
- **Control Center widget** — Quick-access toggle button
- **Start/Stop** — Launch or kill AudioRelay directly from the bar
- **IPC** — Control via command line

## Installation

Clone this repository into your Noctalia plugins directory:

```bash
git clone https://github.com/ceifa/noctalia-audiorelay ~/.config/noctalia/plugins/audiorelay
```

Then add the plugin to your `~/.config/noctalia/plugins.json`:

```json
{
    "states": {
        "audiorelay": {
            "enabled": true,
            "sourceUrl": "local"
        }
    }
}
```

And add the bar widget to your `~/.config/noctalia/settings.json` under `bar.widgets` in your preferred section (`left`, `center`, or `right`):

```json
{
    "id": "plugin:audiorelay"
}
```

Restart Noctalia Shell for changes to take effect.

## IPC Commands

```bash
qs -c noctalia-shell ipc call plugin:audiorelay toggle
qs -c noctalia-shell ipc call plugin:audiorelay start
qs -c noctalia-shell ipc call plugin:audiorelay stop
```

## Settings

| Setting | Default | Description |
|---------|---------|-------------|
| `pollIntervalSec` | `5` | How often to check AudioRelay status (seconds) |

## Requirements

- [Noctalia Shell](https://github.com/noctalia-dev/noctalia-shell) >= 3.6.0
- [AudioRelay](https://audiorelay.net) installed at `/usr/local/bin/audiorelay`
- `sqlite3` for reading connection history

## License

MIT
