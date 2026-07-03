#!/bin/bash
# Window snapping for Karabiner "Hyper" key — replaces Spectacle.
# Usage: window.sh {left|right|top|bottom|full|center}
# Resizes/moves the frontmost window using System Events (AppleScript).
set -euo pipefail

MODE="${1:-}"

case "$MODE" in
    left|right|top|bottom|full|center) ;;
    *)
        echo "Usage: window.sh {left|right|top|bottom|full|center}" >&2
        exit 1
        ;;
esac

osascript - "$MODE" <<'APPLESCRIPT'
on run argv
    set mode to item 1 of argv

    -- Menu bar allowance (px). Bump to ~37 on notched displays if windows hide under the menu bar.
    set menuBar to 25

    -- Main-display resolution (top-left origin at 0,0)
    tell application "Finder"
        set screenRes to bounds of window of desktop
    end tell
    set screenW to item 3 of screenRes
    set screenH to item 4 of screenRes
    set usableH to screenH - menuBar

    if mode is "left" then
        set winPos to {0, menuBar}
        set winSize to {screenW / 2, usableH}
    else if mode is "right" then
        set winPos to {screenW / 2, menuBar}
        set winSize to {screenW / 2, usableH}
    else if mode is "top" then
        set winPos to {0, menuBar}
        set winSize to {screenW, usableH / 2}
    else if mode is "bottom" then
        set winPos to {0, menuBar + (usableH / 2)}
        set winSize to {screenW, usableH / 2}
    else if mode is "full" then
        set winPos to {0, menuBar}
        set winSize to {screenW, usableH}
    else if mode is "center" then
        set cw to screenW * 0.6
        set ch to usableH * 0.7
        set winPos to {(screenW - cw) / 2, menuBar + (usableH - ch) / 2}
        set winSize to {cw, ch}
    else
        return
    end if

    -- Round to integers (System Events wants whole pixels)
    set winPos to {(item 1 of winPos) as integer, (item 2 of winPos) as integer}
    set winSize to {(item 1 of winSize) as integer, (item 2 of winSize) as integer}

    tell application "System Events"
        set frontApp to first application process whose frontmost is true
        -- Nothing to snap if the focused app has no windows (menu-bar app,
        -- Finder with all windows closed, etc.) — bail out quietly.
        if (count of windows of frontApp) is 0 then return
        set frontWin to front window of frontApp
        try
            set position of frontWin to winPos
            set size of frontWin to winSize
        on error errMsg number errNum
            -- e.g. a native-fullscreen window won't accept resize; don't crash.
            log "window.sh: could not resize front window (" & errNum & "): " & errMsg
        end try
    end tell
end run
APPLESCRIPT
