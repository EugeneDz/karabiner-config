# Karabiner-Elements Config

My [Karabiner-Elements](https://karabiner-elements.pqrs.org/) setup — a **Hyper key** on Caps Lock with two nested layers for launching apps and snapping windows.

> ⚠️ **This is my personal config.** Treat it as a reference, not a drop-in — clone it, then change the app targets and keybindings to whatever fits *your* workflow. It's tuned for a single-monitor, no-virtual-desktops setup: fast app switching and window snapping like a lightweight tiling window manager, without the overhead.

The design goal: switch between apps and tile windows the way a Linux tiling WM lets you — keyboard-only, zero mouse, minimal muscle-memory overhead — while staying on one screen.

## Install

Clone into your Karabiner config directory:

```bash
git clone git@github.com:<you>/karabiner-config.git ~/.config/karabiner
```

The last argument to `git clone` sets the destination folder, so it's **independent of the repo name** — whether this repo is called `karabiner-config`, `dotfiles`, or anything else, that final `~/.config/karabiner` path is what Karabiner-Elements reads, and that's the folder name you get.

If `~/.config/karabiner` already exists (Karabiner-Elements creates it on first launch), clone the git metadata in instead:

```bash
git clone --no-checkout git@github.com:<you>/karabiner-config.git ~/.config/karabiner-tmp
mv ~/.config/karabiner-tmp/.git ~/.config/karabiner/
rm -rf ~/.config/karabiner-tmp
cd ~/.config/karabiner && git stash && git checkout .
```

Then restart Karabiner-Elements (or it will pick up `karabiner.json` on next launch).

> **Note:** `scripts/window.sh` is referenced by absolute path in `karabiner.json`, so the config assumes it lives at `~/.config/karabiner/scripts/window.sh`.

## Permissions

Grant these in **System Settings → Privacy & Security**.

### Karabiner-Elements (key remapping)
| Permission | What to enable |
|-----------|----------------|
| **Input Monitoring** | `Karabiner-Elements`, `karabiner_grabber`, `karabiner_observer` |
| **System Extension / Driver** | Click **Allow** for the *Karabiner-VirtualHIDDevice* driver (may need a restart) |
| **Login Items / Background** | Allow Karabiner's background items to launch at login |

### Window snapping (`scripts/window.sh`)
The script drives **System Events** and **Finder** via AppleScript, so it also needs:

| Permission | What to enable |
|-----------|----------------|
| **Accessibility** | Enable **Karabiner-Elements** (it runs the shell command that moves windows) |
| **Automation** | Approve the *"Karabiner … wants to control System Events / Finder"* prompt on first use |

**Troubleshooting:** if snapping does nothing, run the script manually to surface the prompt/error:

```bash
~/.config/karabiner/scripts/window.sh center
```

An error like `-1743` (not authorized) or `-25211` means the Accessibility/Automation grant is missing — approve it and re-run.

## Key bindings

### Hyper key
| Action | Result |
|--------|--------|
| **Hold** Caps Lock | Acts as Hyper (`⌘⌃⌥⇧`) |
| **Right Shift + Caps Lock** | Toggle real Caps Lock |

### App Layer — `F` = **F**ind app
Hold Hyper (Caps) **+ F**, then tap:

| Key | Launches |
|-----|----------|
| `J` | Google Chrome |
| `K` | Ghostty |
| `L` | Finder |
| `M` | Music |

### Window Layer — `S` = re**S**ize
Hold Hyper (Caps) **+ S**, then tap:

| Key | Action |
|-----|--------|
| `H` | Snap left half |
| `L` | Snap right half |
| `K` | Snap top half |
| `J` | Snap bottom half |
| `M` | Center (60% × 70%) |
| `Return` | Full screen |

Window snapping is handled by `scripts/window.sh` (AppleScript / System Events — a lightweight Spectacle replacement).

## Files

| Path | Purpose |
|------|---------|
| `karabiner.json` | Main configuration (profiles + complex modifications) |
| `scripts/window.sh` | Window snap/move helper |
| `assets/complex_modifications/` | Importable rule definitions |

## Notes

- On notched displays, if windows hide under the menu bar, bump `menuBar` in `scripts/window.sh` from `25` to ~`37`.
- `automatic_backups/` is git-ignored (Karabiner rewrites it constantly).
