# Contributing

All work happens on the `dev` branch. `main` only holds the built plugin that `omarchy plugin add` clones, and the `release` workflow publishes it, so this file lives on `dev` only.

## Installing from source

Building needs Node.js and npm (CI uses Node 26).

```bash
git clone -b dev https://github.com/CaioNazario/island-omarchy.git
cd island-omarchy

npm ci
./install.sh
```

`install.sh` builds the plugin, copies it to `~/.config/omarchy/plugins/caionazario.island/`, turns off Omarchy's notifications and OSD, and switches the bar. The shell reloads by itself, without logging out.

It also installs the shortcuts and gestures: it copies `hypr/island.lua` to `~/.config/hypr/island.lua` and adds `require("hypr.island")` to the end of `~/.config/hypr/hyprland.lua`, with a backup. `./install.sh --uninstall` removes the line and the file, goes back to Omarchy's bar and turns its notifications and OSD back on.

To update a source install: `git pull`, `npm ci` and `./install.sh` again.
