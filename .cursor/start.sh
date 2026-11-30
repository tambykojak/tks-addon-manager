#!/usr/bin/env bash
# Cloud agent start step. Runs on every boot, before Cursor opens the environment.json terminals.
# Cursor only launches those terminals when start is set, so this must exist and exit promptly.
set -euo pipefail

cd "$(dirname "${BASH_SOURCE[0]}")/.."

# The TKAM and Web terminals start after this exits. Detach the helper that opens their
# windows and minimizes them to the dock so it outlives this step.
setsid nohup bash .cursor/dock-windows.sh >/tmp/dock-windows.log 2>&1 < /dev/null &
