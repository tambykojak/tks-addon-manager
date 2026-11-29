#!/usr/bin/env bash
# Starts the site when an agent machine boots. The site only; nothing else.
set -euo pipefail

cd "$(dirname "${BASH_SOURCE[0]}")/.."

# Web/astro.config.mjs
port=4321

if (echo >/dev/tcp/127.0.0.1/"$port") >/dev/null 2>&1; then
  echo "start.sh: site already listening on ${port}; not starting another" >&2
  exec sleep infinity
fi

cd Web
exec pnpm dev
