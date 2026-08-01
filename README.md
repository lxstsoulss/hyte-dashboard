# HYTE Dashboard

A full-screen vertical dashboard widget for [DankMaterialShell](https://github.com/AvengeMedia/DankMaterialShell), built for the secondary touchscreen on the HYTE Y70 Touch case — and any other tall, narrow display.

Clock, weather, a full media player with album art, and live system resources, all in a single panel that scales to whatever screen you give it.

## Why

HYTE's Nexus software is Windows-only, so on Linux the Y70's 1100×3840 panel is just an idle DisplayPort output. This turns it into something useful without any vendor software: the panel is a normal display, and DMS already exposes the services needed to fill it.

It is not HYTE-specific. Everything scales from the panel width, so it works on any vertical secondary display.

## Features

**Clock** — time and localized long date.

**Weather** — condition icon, temperature, city, humidity and feels-like, from DMS's `WeatherService`.

**Media player**
- Album art as a rounded square, with the same art blurred and darkened behind the card
- Title, artist and album
- Material 3 animated wave progress bar that only oscillates while playing; tap to seek
- Shuffle, previous, play/pause, next, repeat — repeat cycles off → playlist → track
- Volume slider with drag support and a mute toggle
- **Accent colour is extracted from the album art** and applied to the progress bar, volume fill and play button, with a smooth transition on track change

**Resources** — CPU, memory (used/total) and temperature with animated bars, plus the CPU model. Temperature turns red above 80 °C. Backed by [`dgop`](https://github.com/AvengeMedia/dgop).

## Requirements

- [DankMaterialShell](https://github.com/AvengeMedia/DankMaterialShell) ≥ 1.2.0
- [Quickshell](https://github.com/quickshell-mirror/quickshell)
- [`dgop`](https://github.com/AvengeMedia/dgop) — optional, only for the resources card

## Install

```bash
git clone https://github.com/USER/hyte-dashboard.git
cd hyte-dashboard
./install.sh
```

The script copies the plugin into `~/.config/DankMaterialShell/plugins/HyteDashboard/` and prints the next step.

Then register it as a desktop widget. Either use the DMS settings UI, or add an instance directly to `~/.config/DankMaterialShell/settings.json` under `desktopWidgetInstances` — **stop DMS first**, or it will overwrite your edit on exit:

```json
{
  "id": "hyteDash",
  "widgetType": "hyteDashboard",
  "name": "HYTE Dashboard",
  "enabled": true,
  "config": {
    "clickThrough": false,
    "displayPreferences": ["DP-1"]
  },
  "positions": {
    "DP-1": { "x": 0, "y": 52, "width": 1100, "height": 3768 }
  }
}
```

```bash
systemctl --user stop dms.service
# edit settings.json
systemctl --user start dms.service
```

Replace `DP-1` with your output name (`niri msg outputs`, or `wlr-randr`) and the geometry with your panel's. The `y` offset leaves room for the bar; drop it to `0` if you have no bar on that screen.

Keep `clickThrough` at `false` — with `true`, input passes through and the media controls stop responding.

## Tuning

All sizes derive from one unit at the top of `HyteDashboard.qml`:

```qml
property real u: width / 1000
```

Every font size and margin is a multiple of it, so the panel adapts to any width without per-screen tweaking. To rebalance the type scale, change these:

```qml
property real fClock: 190 * u   // clock
property real fBig:   110 * u   // temperature, control buttons
property real fTitle:  54 * u   // section and track titles
property real fSub:    42 * u   // secondary text
property real fSmall:  34 * u   // labels and readouts
```

Card transparency is `cardOpacity` (default `0.8`). The backdrop blur behind the album art is the `MultiEffect` block in the music card — `blur` for strength, `brightness` for how much it is darkened. Darkening matters: without it, text competes with the artwork.

Wave amplitude is `amp: 5 * u` on the `M3WaveProgress`.

## Notes

Rotated panels are handled by the compositor, not by this widget. On niri:

```kdl
output "DP-1" {
    mode "3840x1100@60"
    transform "270"
    position x=3840 y=0
}
```

The widget then sees a 1100×3840 surface and lays itself out vertically.

If the panel renders but nothing appears, check that the plugin sits in `~/.config/DankMaterialShell/plugins/` — the `PLUGINS/` folder shipped inside the DMS install is examples only and is not scanned.

## License

MIT
