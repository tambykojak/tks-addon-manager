#!/usr/bin/env bash
# Prerequisites: background services the apps need running before their terminals start.
# TKAM and Web need none. The app processes run in environment.json terminals, not here.
#
# Desktop layout: once the terminals bring up the TKAM window and the site, minimize the
# TKAM window and leave the site open in a browser.
set -euo pipefail

echo "start: no background services required"

# Update the default branch on every agent start. Fast-forward only: never merge, rebase, or
# switch branches. A failure is logged and the script keeps going so the desktop still starts.
git fetch --quiet origin || echo "start: git fetch failed"
DEFAULT_BRANCH=$(git remote show origin 2>/dev/null | sed -n 's/^ *HEAD branch: //p' || true)
if [ -z "$DEFAULT_BRANCH" ]; then
  echo "start: could not find the default branch"
elif [ "$(git branch --show-current)" = "$DEFAULT_BRANCH" ]; then
  git pull --ff-only --quiet origin "$DEFAULT_BRANCH" || echo "start: could not fast-forward $DEFAULT_BRANCH"
else
  # Not on the default branch, so update its local ref without changing the checkout.
  git fetch --quiet origin "$DEFAULT_BRANCH:$DEFAULT_BRANCH" || echo "start: could not update local $DEFAULT_BRANCH"
fi

# Waits for the window matching $1 (an xdotool name regex), then minimizes it.
wait_for_window() {
  local pattern="$1" deadline ids id
  deadline=$((SECONDS + 900))
  while (( SECONDS < deadline )); do
    ids="$(xdotool search --onlyvisible --name "$pattern" 2>/dev/null || true)"
    if [[ -n "$ids" ]]; then
      for id in $ids; do
        xdotool windowminimize "$id" 2>/dev/null || true
      done
      echo "minimized: $pattern"
      return 0
    fi
    sleep 1
  done
  echo "timed out waiting for window: $pattern" >&2
  return 1
}

# Waits for the site on port 4321, then opens it in Chrome and leaves it open. Uses the
# google-chrome wrapper when present: xdg-open bypasses its first-run and default-browser flags.
open_site() {
  local deadline
  deadline=$((SECONDS + 900))
  until (exec 3<>/dev/tcp/127.0.0.1/4321) 2>/dev/null; do
    if (( SECONDS >= deadline )); then
      echo "site never listened on port 4321" >&2
      return 1
    fi
    sleep 1
  done
  if command -v google-chrome >/dev/null 2>&1; then
    google-chrome "http://localhost:4321" >/dev/null 2>&1 &
  else
    xdg-open "http://localhost:4321" >/dev/null 2>&1 &
  fi
  echo "opened: http://localhost:4321"
}

layout_desktop() {
  wait_for_window "Addon Manager \(TKAM\)"
  open_site
}

if ! command -v xdotool >/dev/null 2>&1; then
  echo "start: xdotool not installed, skipping desktop layout"
  exit 0
fi

# The windows appear only after the terminals start, which is after this step. The watcher
# runs detached so this step can finish while it waits.
export -f wait_for_window open_site layout_desktop
setsid nohup bash -c layout_desktop >/tmp/desktop-layout.log 2>&1 </dev/null &
echo "start: desktop layout watcher running in background (log: /tmp/desktop-layout.log)"
