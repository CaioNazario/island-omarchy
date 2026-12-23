# Island Desktop

A bar plugin for **[Omarchy](https://omarchy.org/)** (Hyprland + Quickshell) that replaces the default bar with three floating pills.

The middle pill, the **Island**, works like a Dynamic Island for the desktop: it grows and shrinks with the context and brings together notifications, music, volume, brightness, calendar, quick controls and other system information. The side pills show widgets, grouped into **environments** you switch with a swipe or a shortcut.

![The Island bar with the music and calendar card open](https://raw.githubusercontent.com/CaioNazario/island-omarchy/dev/docs/screenshots/hero.png)

---

## Features

### The Island

When compact, the Island shows the weather, the clock and the day of the week.

When expanded, it can show:

- Notifications
- Music and playback controls, with waves that pulse while playing
- Volume and brightness
- Volume mixer: outputs, per-app volume and microphone
- Calendar
- Quick controls
- Wi‑Fi: connection stats, a QR code to share the network, speed test and DNS
- Bluetooth
- Display: brightness, text size and monitor scale
- Battery: details and power profile
- AI usage
- Pomodoro: focus and break cycles with their settings

Only one mode is open at a time.

| Music and calendar | AI usage |
|---|---|
| ![The center card with music](https://raw.githubusercontent.com/CaioNazario/island-omarchy/dev/docs/gifs/music.gif)<br>![The calendar](https://raw.githubusercontent.com/CaioNazario/island-omarchy/dev/docs/gifs/calendar.gif) | ![AI usage](https://raw.githubusercontent.com/CaioNazario/island-omarchy/dev/docs/gifs/ai-usage.gif) |

| Wi‑Fi | Bluetooth |
|---|---|
| ![Quick controls with the Wi‑Fi panel](https://raw.githubusercontent.com/CaioNazario/island-omarchy/dev/docs/gifs/wifi.gif) | ![Quick controls with the Bluetooth panel](https://raw.githubusercontent.com/CaioNazario/island-omarchy/dev/docs/gifs/bluetooth.gif) |

| Volume mixer | Battery |
|---|---|
| ![Volume mixer](https://raw.githubusercontent.com/CaioNazario/island-omarchy/dev/docs/gifs/mixer.gif) | ![Battery](https://raw.githubusercontent.com/CaioNazario/island-omarchy/dev/docs/gifs/battery.gif) |

### Environments

An environment is a named set of widgets for the two side pills. The left pill starts with the environment button, followed by the environment's widgets; the right pill holds the environment's widgets next to the fixed buttons (notifications, Wi‑Fi, volume, battery and quick controls). Only one environment is active at a time, the same on every monitor.

![The bar in the default environment](https://raw.githubusercontent.com/CaioNazario/island-omarchy/dev/docs/screenshots/bar-default.png)

![The bar in a custom environment with music and widgets from other plugins](https://raw.githubusercontent.com/CaioNazario/island-omarchy/dev/docs/screenshots/bar-plugins.png)

Island ships with four:

| Environment | Left | Right |
|---|---|---|
| Default | AI usage | Hardware |
| Work | Next event, Pomodoro, AI usage | Hardware, GitHub |
| Studies | Day progress, Pomodoro | Note |
| Weekend | Music | Date countdown |

You can have up to six. The first one can be renamed and changed, but not deleted.

To switch environments:

- Scroll horizontally over the bar (two fingers on the touchpad, or a tilting wheel)
- `Super+Ctrl+Alt+→` / `Super+Ctrl+Alt+←`
- Click one of the dots on the environment button
- Click its tab in the environment editor

### Widgets

| Widget | Shows | Click |
|---|---|---|
| AI usage | Session and weekly limits | Opens the AI card |
| Hardware | CPU, RAM, GPU, temperature and network | Opens the quick controls |
| Next event | Today's next event | Opens the calendar |
| Pomodoro | A status dot, the time left and a progress bar, or (optionally) the full controls | Opens the Pomodoro card |
| Music | What's playing now | Opens the music player |
| GitHub | Your open PRs and how many wait for your review | — |
| Day progress | How much of the day has passed | — |
| Date countdown | Days until a date | — |
| Note | A short note pinned to the bar | Edits the note |

The date countdown's name and date are set in `settings.json` (`countdownName` and `countdownDate`, as `YYYY-MM-DD`).

Widgets never push the Island or the fixed buttons. When space runs out, the Hardware widget drops its blocks (network, GPU, temperature), and then whole widgets disappear, starting with the one farthest from the Island.

Data sources used only by widgets (hardware, AI usage, GitHub) run only while one of their widgets is in the active environment.

#### Widgets from other plugins

Bar widgets from other Omarchy plugins, such as [omaplug](https://github.com/fross100/omaplug) or [OmaSettings](https://github.com/twiking/omasettings), can live in the pills next to the Island's own widgets. They show up in the editor under **Omarchy plugins**, and you add, move and remove them like any other widget. Their panels open right below the bar, one at a time, and opening an Island mode closes them.

Omarchy's own widgets (clock, audio, Bluetooth…) aren't offered: they expect Omarchy's full bar. A widget that needs its plugin's own service won't fully work, because Omarchy doesn't hand that service to third-party bars. If a plugin is removed, its widget stays in the environment and simply isn't drawn.

### Environment editor

Click the environment button, at the start of the left pill, to open the editor inside the island. In the **Environments** tab you can:

- Create, rename, change the icon of and delete environments
- Add widgets by clicking them in the catalog, or by dragging them onto a pill
- Choose which pill a click adds to (left or right)
- Reorder widgets by dragging them on the bar itself, or click a widget on the bar to move it one step, send it to the other pill or remove it

![The environment editor](https://raw.githubusercontent.com/CaioNazario/island-omarchy/dev/docs/screenshots/editor.png)

Every change is saved right away. **Done**, `Esc`, a click outside or another click on the environment button closes the editor.

The other tabs are **Appearance** (see [Appearance](#appearance)), **Weather** (choose your city, see [Weather](#weather)) and **Settings** (who handles notifications and the OSD, see [Notifications](#notifications)).

### Language

The interface is in English by default. The **Language** switch in the footer of the editor's Environments tab changes it to Portuguese (Brazil) and back, right away (`language` in `settings.json`). Environment names you've edited stay as you wrote them.

### Appearance

The **Appearance** tab of the editor styles the pills, the Island and the notification banner together. Each section only shows the controls that apply to the current choice, and every change shows up on the bar as you make it.

![The Appearance tab of the editor](https://raw.githubusercontent.com/CaioNazario/island-omarchy/dev/docs/screenshots/appearance.png)

- **Size**: Automatic, Small, Medium or Large. It scales the whole Island UI (bar, open Island, panels and editor). On Automatic, each monitor gets its own size: small on laptops and fractional scaling, large on QHD and 4K at scale 1. On small monitors the size drops until everything fits.
- **Style**: three presets. *Default* is the original design and undoes every tweak; *Glass* is clear glass: the desktop blurred behind a light tint, with light along the edges; *Aurora* is a gradient with film grain.
- **Theme**: Default or High contrast, with a purple or white accent.
- **Background**: on or off; solid (the theme color, none, or one of 10 dark colors), a gradient (11 palettes, plus one taken from your Omarchy theme) or glass. The gradient strength backs off as needed to keep text readable. Opacity follows the theme or is set by hand.
- **Shape**: the design's corners, rounded with a chosen radius, square, or the same rounding as your Hyprland windows.
- **Shadow** and **border**: on or off, with strength, width and opacity.
- **Effects**: compositor blur behind the bar and film grain over the background.

The same bar with a gradient background and with a solid one:

![The bar with a gradient background](https://raw.githubusercontent.com/CaioNazario/island-omarchy/dev/docs/screenshots/bar-default.png)

![The bar with a solid background](https://raw.githubusercontent.com/CaioNazario/island-omarchy/dev/docs/screenshots/bar-solid.png)

Everything is stored under `appearance` in `~/.config/island/settings.json`. Without any change, the bar looks like the original design.

#### Liquid glass

New in 0.12.0. Pick **Glass** under Style or Fill and the bar, the open island and the notifications turn into clear glass: your wallpaper blurred behind a light tint, with a thin line of light along the edges and a reflection that follows the pointer. It needs Hyprland's blur (`decoration:blur:enabled`); without it the background stays opaque and only the light remains.

![The bar with the glass background](https://raw.githubusercontent.com/CaioNazario/island-omarchy/dev/docs/screenshots/bar-glass.png)

![The open island in glass, with the music and calendar card](https://raw.githubusercontent.com/CaioNazario/island-omarchy/dev/docs/screenshots/glass.png)

Selected and hovered items wear the same glass in every style. The look is adapted from [omadock](https://github.com/thepathless/omadock) (MIT).

### Auto-hide

> Planned, not available yet.

When it lands, auto-hide will be off by default and switched on in the environment editor. With it on, the bar won't reserve space at the top of the screen: it slides out of view and comes back when the pointer pushes against the top edge, or when the Island opens a mode (a notification, `Super+S`…).

### Notifications

The Island can be the session's notification server and show the volume and brightness overlay (the OSD), in place of Omarchy's own toasts and OSD. Turning Omarchy's `omarchy.notifications` and `omarchy.osd` plugins off changes your Omarchy configuration, so the Island never does it without your say-so:

- **Until you agree**, the Island is only a bar. Omarchy keeps showing notifications and the OSD, and its shortcuts (`Super+,`…) keep working.
- **The first time**, if those plugins are still on, a notification in the Island asks whether it should take over. It shows once. Click it to open the **Settings** tab of the editor; nothing changes until you flip the switch.
- **To turn it on:** open the editor (the environment button, at the start of the left pill) → **Settings** → **Island handles notifications and OSD**. The switch runs `omarchy plugin disable omarchy.notifications` and `omarchy plugin disable omarchy.osd` for you.
- **To turn it off:** flip the same switch. The Island lets go first and then runs `omarchy plugin enable` on both, so Omarchy's toasts and OSD come back.
- **Dismissed the question by mistake?** It doesn't come back, but the switch is always in the **Settings** tab.
- **Already turned both plugins off yourself** (or installed from source with `./install.sh`)? The Island handles them from the start and doesn't ask.
- If you run `omarchy plugin enable|disable` by hand, the Island notices within a minute and follows.

Each switch takes a few seconds, and the shell can freeze meanwhile: Omarchy rebuilds every plugin panel whenever a plugin is turned on or off, and the Island can't speed that up. The switch is locked until it's done. A notification that arrives in the instant of the switch can be lost.

The switch only covers notifications and the volume/brightness overlay. Music (a video playing in your browser, for instance) and the other widgets show up in the Island either way.

Once the Island handles them, notifications appear in it and are kept in a list.

In Chrome, Brave and other Chromium browsers, web notifications show the service they came from, such as WhatsApp, Discord or YouTube. Firefox doesn't send that information, so its notifications just say Firefox.

There is also **Do not disturb**, and Omarchy's notification shortcuts and scripts (`Super+,`, `omarchy toggle notification-silencing`…) keep working: they talk to the Island while it handles notifications.

### Pomodoro

The Pomodoro widget in the bar is a small pill: a status dot in the color of the stage, the time left and a progress bar. Turn on **Controls in the bar** in the settings and it becomes a row with Restart, Skip, Start/Pause, a gear (opens the settings in the Island) and a minimize button (back to the small pill). When the bar is short on space, it shrinks back to the pill and then to the dot.

Click the widget to open the card: the clock, **Restart**, **Skip** and **Start/Pause** buttons, and a progress bar. The gear opens the settings right inside the Island (shortcuts while the card is open: `Space` starts or pauses, `R` restarts, `S` skips, `M` toggles the settings). The timer keeps counting with the card closed.

- **Cycle**: 1 to 24 sessions, each a focus followed by a break. Durations are the same for every session (**Global**) or set per session (**Individual**). **Start automatically** begins the next focus after a break; breaks always start by themselves.
- **Sound**: when a break ends by itself (not when you skip it), the Island plays a sound. Pick **Soft**, **Bell** or **Alarm**, or turn it **Off**, under **Break end sound** in the settings; choosing one plays it. It uses the freedesktop sound theme through `pw-play` (PipeWire), with `paplay` as a fallback, and stays silent if neither is there. No sound plays if the computer wakes from suspend long after the break ended.
- **Break screen**: every break covers each monitor with a wallpaper, a short instruction ("Stand up.", "Drink some water."…) and the time left. Pick one of four wallpapers or your own image (the **+** tile opens the desktop file chooser; hover your image and click its **×** to remove it, which leaves the file alone), and use **Test break** to see it without touching the cycle. The monitor with the focus takes the keyboard while the break screen is up.
- **Leaving a break**: move the mouse to the top of the screen (or hold `Esc` for 2 seconds) to reveal **Skip break**, which ends the break right away, and **Emergency**, which asks first and then closes the screen while the break timer keeps running.
- The settings are saved in `~/.config/island/settings.json` (`pomodoro`); the timer state, in `~/.local/state/island/state.json`.

Activities for breaks (playing a link while you rest) aren't part of this version.

### Music

Works with any player that implements **MPRIS**, including Spotify and players running in the browser. Shows the album art, title, artist and playback controls.

### Center card

The center card brings together the music that's playing, the week or month calendar, and today's events from your calendar's ICS feed (see [Calendar](#calendar)). A click on the compact Island opens it, or opens just the calendar, depending on the `clickAction` setting.

### Calendar

Events come from a private ICS feed, for example Google Calendar's (read-only). In Google Calendar: **Settings → (your calendar) → Integrate calendar → Secret address in iCal format**. Store the URL in the keyring, without passing it on the command line:

```bash
secret-tool store --label="Island: calendar (ICS)" service island kind calendar-ics
```

The command asks for the value in the terminal: paste the URL. The Island reads the URL from the keyring each time it refreshes the feed (every 15 minutes) and keeps it only in memory. To stop using it: `secret-tool clear service island kind calendar-ics`.

Single, all-day and recurring events (`RRULE`, `EXDATE`) are supported, as well as edited or cancelled occurrences. Anyone with the URL can read your whole calendar: don't paste it into an issue, a log or a config file, and create a new one in Google if it leaks. Google takes a while to reflect changes in the feed (from minutes to a few hours).

### Weather

From Open-Meteo, with no API key. The city comes from, in this order:

1. The city you chose in the **Weather** tab (saved as `weatherLocation` in `~/.config/island/settings.json`)
2. Omarchy's city (`omarchy weather location`)
3. Automatic detection from your IP (wttr.in, then ipwho.is if wttr.in is down)

**The Weather tab.** Open the editor (the environment button, at the start of the left pill) → **Weather**. It shows the city in use and where it comes from (*Chosen here*, *From Omarchy* or *Automatic*), searches cities by name (up to 20 results) and has **Clear**, which drops your choice and goes back to Omarchy's city or the automatic one. A city you pick applies right away.

**The city hint.** If none of those finds a city, and the weather services answered (being offline doesn't count) twice in a row, a notification says "Couldn't find your city. Click to choose one." It shows once; clicking it opens the Weather tab. Until there's a city, the weather is hidden from the Island.

### Quick controls

Open them with the arrow on the right pill or with `Super+S`.

![Quick controls](https://raw.githubusercontent.com/CaioNazario/island-omarchy/dev/docs/screenshots/quick.png)

They include:

- Volume (the icon opens the volume mixer) and brightness
- Wi‑Fi and Bluetooth
- Night light (Omarchy's hyprsunset)
- Do not disturb
- Display (brightness, `omarchy-display-text-size` and monitor scale)
- Keep the screen on (the same as `omarchy toggle idle`)
- Screen recording (Omarchy's capture menu)
- Dictation (Voxtype, if installed)
- Settings (Omarchy's setup menu)
- Power: suspend, restart, shut down, log out and lock, through Omarchy's commands

![The power row](https://raw.githubusercontent.com/CaioNazario/island-omarchy/dev/docs/screenshots/power.png)

Omarchy's volume and brightness keys open the Island instead of Omarchy's OSD. Other OSD messages (microphone, shutting down…) show up in a mode of their own.

### Hardware

CPU, RAM, Intel or AMD GPU, temperature and network.

### Battery

The bar draws the battery with the level inside: green from 80%, red up to 20%, and a bolt while charging. A click opens a panel with capacity, time left, charge cycles and power draw (`omarchy-battery-status`), and the power profile (`omarchy-powerprofiles-set`).

### AI usage

The Island shows the usage limits and the tokens per day and per model for **Claude** and **Codex**, from the records of `omarchy-agent-usage-update`, which it runs the same way Omarchy's agents widget does.

> See [AI usage: read first](#ai-usage-read-first).

---

## How it works

The Island has two kinds of modes.

### Transient

Opened automatically by events, and gone after a few seconds:

- `notif`
- `music`
- `volume`
- `brightness`
- `osd` (other OSD messages)
- `env` (the environment's name when you switch)

Hovering the Island keeps the mode open.

### Fixed

Opened by a click or a shortcut, and kept open until you:

- Click outside
- Press `Esc`
- Trigger something else

Fixed modes: `stack` (notification list), `calendar`, `quick`, `wifi`, `bt`, `mixer`, `display`, `battery`, `ai`, `note`, `pomodoro`.

### Events don't interrupt what you opened

Automatic events respect the fixed mode that's open. For example:

- A notification doesn't replace an open calendar: it shows up as a banner below the Island.
- A new song doesn't open the music mode while another fixed mode is open.

This keeps the interface from jumping around while you're using a control.

### Interactions

- **Click the compact Island:** opens the center card or the calendar, depending on the `clickAction` setting.
- **Click a notification:** opens the notification list.
- **Scroll down over the bar** (any of the three pills, mouse or touchpad): opens the notification list; **up** closes it. Inside the list, scrolling up scrolls the list and only closes it at the top.
- **Three fingers down on the touchpad:** opens the notification list; **up** closes it.
- **Click the environment button:** opens the environment editor.
- **`Super+S`:** opens the quick controls.
- **`Super+Ctrl+Alt+←/→`:** switches environments.
- **`Esc`:** closes the current fixed mode.

The shortcuts and gestures are Hyprland binds that call the Island's `island` IPC target (`toggleQuick`, `openStack`, `closeStack`, `nextEnvironment`, `previousEnvironment`), in `hypr/island.lua`.

---

## Architecture

```
src/core/       Pure TypeScript rules (Island states, notification routing, environments,
                appearance, calendar and weather parsing, formatting), tested with Vitest
plugin/         The plugin: manifest.json, Bar.qml (one bar per monitor) and Service.qml
                (state that survives reloads, IPC)
  system/       Data sources: PipeWire, MPRIS, UPower, NetworkManager, BlueZ, the notification
                server, /proc and /sys, Open-Meteo and GitHub over HTTP, the AI usage records,
                the ICS feed and Hyprland options
  ui/           QML components: pills, Island, modes, center card, widgets, editor
  shaders/      Gradient, film grain and glass shaders (.frag sources and compiled .qsb)
hypr/           Island shortcuts and gestures (island.lua)
dev/            Harness that hosts the plugin in a nested Hyprland
scripts/        Build, the nested Hyprland driver and the shader check
specs/          Behavior specs
design/         Design reference extracted from the prototype
```

`src/core` is compiled to ES modules (`.mjs`) that the QML imports directly.

---

## Requirements

- **Omarchy 4** (Quickshell 0.3, Hyprland 0.56)

### Optional features

**Weather:** a city (see [Weather](#weather)).

**AI usage:** logged in to one or both:

- Claude Code — `~/.claude/.credentials.json`
- Codex CLI — `~/.codex/auth.json`

**Calendar:** `secret-tool` (libsecret) and your feed's ICS URL (see [Calendar](#calendar)).

**GitHub:** [`gh`](https://cli.github.com/), logged in (`gh auth login`). The Island only reads the token with `gh auth token` and keeps it in memory.

---

## Installation

```bash
omarchy plugin add https://github.com/CaioNazario/island-omarchy.git
omarchy plugin enable caionazario.island
```

That's all. There's no manual step for notifications: the Island starts as a bar only, and Omarchy's notifications and OSD keep working. The first time, a notification asks whether the Island should take them over; you can also decide any time in the editor's **Settings** tab, and turn it back off there (see [Notifications](#notifications)).

### Shortcuts and gestures

The plugin ships the Island's shortcuts and gestures in `hypr/island.lua`. To turn them on, add this to the end of `~/.config/hypr/hyprland.lua`:

```lua
dofile(os.getenv("HOME") .. "/.config/omarchy/plugins/caionazario.island/hypr/island.lua")
```

- `Super+S`: quick controls (takes this key away from Omarchy's scratchpad)
- `Super+Ctrl+Alt+←/→`: switch environments
- Three fingers down on the touchpad: open the notification list; up: close it
- Volume and brightness keys: the same keys, now rebound to the commands that reach the Island's OSD (Omarchy 4.5 handles them inside the shell, which skips the Island)

Since the file lives inside the plugin, `omarchy plugin update` updates the shortcuts too. Don't repeat these binds in your `bindings.lua`: Hyprland would run both.

The same module lets outside clicks dismiss Island panels and notifications without blocking scrolling in other windows. After updating the plugin, reload Hyprland to load new bindings. For a source installation, run `./install.sh` again to update the copied module.

### Settings

Most settings are in the editor's tabs: environments, appearance, the weather city, and who handles notifications and the OSD. The rest live in `~/.config/island/settings.json`, and changes to the file apply right away.

### From source

To build and install from the `dev` branch, see [CONTRIBUTING.md](https://github.com/CaioNazario/island-omarchy/blob/dev/CONTRIBUTING.md).

---

## Updating

```bash
omarchy plugin update caionazario.island
```

### Coming from 0.10.0 or 0.10.1

Versions 0.10.0 and 0.10.1 briefly used the plugin id `caionazario.island`; 0.10.2 goes back to `caionazario.island`, the id of every other release, so `omarchy plugin update` keeps working. If you installed one of those two, reinstall instead of updating:

```bash
omarchy plugin remove island-desktop
omarchy plugin add https://github.com/CaioNazario/island-omarchy.git
omarchy plugin enable caionazario.island
```

Your environments and settings live in `~/.config/island/` and are kept. If you added the shortcuts by hand, change the path in `~/.config/hypr/hyprland.lua` from `plugins/island-desktop/` back to `plugins/caionazario.island/`. A source install just needs `./install.sh` again: it removes the `caionazario.island` folder.

---

## Uninstalling

Remove the plugin, then bring back Omarchy's bar. If you let the Island take over notifications and the OSD, bring those back too (turn the switch off in the editor's **Settings** tab before removing it, or run the commands below):

```bash
omarchy plugin remove caionazario.island
omarchy plugin enable omarchy.bar
omarchy plugin enable omarchy.notifications
omarchy plugin enable omarchy.osd
```

If you turned on the shortcuts and gestures, delete the `dofile(...)` line you added to `~/.config/hypr/hyprland.lua`. For a source install, `./install.sh --uninstall` does all of this.

Your settings and state stay behind, in case you install it again. To remove them too:

```bash
rm -rf ~/.config/island ~/.local/state/island
secret-tool clear service island kind calendar-ics   # only if you set up the calendar
```

---

## AI usage: read first

The Island doesn't read credentials or call usage APIs on its own. It runs `omarchy-agent-usage-update` (the same collector as Omarchy's agents widget) every 15 minutes, while the AI widget is in the active environment, and reads its records in `~/.local/state/omarchy/agents/usage/`.

The limits depend on Omarchy's collector: Claude's uses Claude Code's credential to call a usage endpoint that isn't a public API and may change.

Without a CLI login, the widget is still there but only shows **"AI"**. To stop using this feature, turn the providers off with `aiClaudeEnabled` and `aiCodexEnabled` in `settings.json`.

---

## Limitations

Currently:

- Not built yet: auto-hide (the rules exist in the core, but the bar doesn't use them) and a complete settings window (some settings are only in `settings.json`).
- The calendar is read-only (ICS feed): it doesn't create or edit events. It doesn't support `RDATE`, or `RRULE` with `BYSETPOS`, `BYWEEKNO`, `BYYEARDAY`, `WKST` (weeks always start on Monday), a `BYDAY` ordinal beyond ±5 (it counts within the month) or a frequency below daily: those events only show their first occurrence. In a feed's time zone definitions (`VTIMEZONE`), only the 32 most recent observances are used, and an observance whose rule is heavier than a daylight saving rule is ignored. At most 10,000 events that may fall in the visible days are read from a feed; any beyond that are skipped.
- The hardware widget reads AMD and Intel GPUs. NVIDIA doesn't show up.
- Firefox notifications don't show the web service they came from.
- There's no light theme and no action buttons on notifications: a click opens the app or the site.
- There's no system tray (AppIndicator) and no keyboard layout switcher.
- The bar only sits at the top of the screen.

---

## Development

```bash
npm ci
make test    # Vitest on src/core
make lint    # ESLint, Prettier, tsc, the core modules in the QML engine, and qmllint
make build   # dist/caionazario.island/
make dev     # nested Hyprland in a window, running the plugin through the dev/ harness
make smoke   # the same without interaction: 5 hot reloads, fails on any error in the log
```

The harness runs on its own D-Bus, with `XDG_CONFIG_HOME`/`XDG_STATE_HOME` under `dist/xdg`: it doesn't compete for your session's notifications or write to your settings. To drive the Island from outside: `scripts/nested.sh serve`, `scripts/nested.sh ipc dev open quick`, `scripts/nested.sh notify "Title" "Body"`, `scripts/nested.sh shot` and `scripts/nested.sh stop`.

The source lives on the [`dev`](https://github.com/CaioNazario/island-omarchy/tree/dev) branch; `main` only holds the built plugin, one `build: vX.Y.Z` commit per release.

---

## Specs and design

The Island's behavior is documented in [`specs/`](https://github.com/CaioNazario/island-omarchy/tree/dev/specs), starting with [`specs/00-visao-geral.md`](https://github.com/CaioNazario/island-omarchy/blob/dev/specs/00-visao-geral.md). The visual reference is in [`design/`](https://github.com/CaioNazario/island-omarchy/tree/dev/design), and the development conventions in [`AGENTS.md`](https://github.com/CaioNazario/island-omarchy/blob/dev/AGENTS.md). Specs and conventions are written in Brazilian Portuguese.

---

## Debugging

Logs of the Omarchy shell, where the plugin runs:

```bash
qs log -p /usr/share/omarchy/shell
```

Harness logs: `dist/dev.log`.

---

## License

MIT

The shaders and part of the appearance formulas come from [omadock](https://github.com/thepathless/omadock) (MIT); the license notice is in [`plugin/NOTICE`](https://github.com/CaioNazario/island-omarchy/blob/dev/plugin/NOTICE).
