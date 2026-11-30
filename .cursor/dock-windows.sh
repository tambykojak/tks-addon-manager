#!/usr/bin/env bash
# Opens the Web dev site in Chrome and minimizes it and the TKAM window to the dock once each is up.
# Started detached by start.sh; log in /tmp/dock-windows.log.
set -uo pipefail

export DISPLAY="${DISPLAY:-:1}"

TKAM_TITLE="TK's Addon Manager (TKAM)"
WEB_URL="http://localhost:4321/"
WEB_CLASS="TKAMWeb"
# TKAM compiles Rust on its first run, so allow a long wait.
TIMEOUT_SECONDS="${DOCK_WINDOWS_TIMEOUT:-1800}"

log() { echo "$(date '+%H:%M:%S') $*"; }

wait_for() {
  local what="$1"; shift
  local deadline=$((SECONDS + TIMEOUT_SECONDS))
  until "$@" >/dev/null 2>&1; do
    if ((SECONDS >= deadline)); then
      log "gave up waiting for $what"
      return 1
    fi
    sleep 2
  done
  log "$what is up"
}

find_window() { xdotool search --onlyvisible "$@" | head -n 1; }
has_window() { [ -n "$(find_window "$@")" ]; }

minimize() {
  local label="$1"; shift
  local id
  if wait_for "$label window" has_window "$@"; then
    id="$(find_window "$@")"
    # Let the window finish mapping, or the window manager can restore it.
    sleep 3
    xdotool windowminimize "$id" && log "minimized $label ($id)"
  fi
}

wait_for "X display $DISPLAY" xdotool getdisplaygeometry || exit 1

dock_web() {
  wait_for "Web dev server" curl -fsS -o /dev/null "$WEB_URL" || return
  google-chrome --user-data-dir=/tmp/tkam-web-chrome --class="$WEB_CLASS" \
    --no-first-run --no-default-browser-check --new-window "$WEB_URL" \
    >/tmp/tkam-web-chrome.log 2>&1 &
  minimize "Web" --class "$WEB_CLASS"
}

dock_tkam() {
  minimize "TKAM" --name "^${TKAM_TITLE//[()]/.}\$"
}

dock_web &
dock_tkam &
wait
