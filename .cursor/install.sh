#!/usr/bin/env bash
# Cloud agent build step. Runs on every environment build, so keep it idempotent.
set -euo pipefail

cd "$(dirname "${BASH_SOURCE[0]}")/.."

# Bring main up to date so dependencies install against it and agents branch off it.
# Never switch branches or discard work: only fast-forward a clean main checkout.
if git fetch origin main; then
  if [ "$(git symbolic-ref --short -q HEAD)" = "main" ] && [ -z "$(git status --porcelain)" ]; then
    git merge --ff-only origin/main
  fi
else
  echo "install.sh: could not fetch origin main; continuing with the current checkout" >&2
fi

(cd TKAM && pnpm install --frozen-lockfile)
(cd Web && pnpm install --frozen-lockfile)
cargo fetch --manifest-path TKAM/src-tauri/Cargo.toml

# Tauri checks its bundled Outputs/ resource at compile time. Building the debug app here
# keeps the TKAM terminal's first `tauri dev` from compiling every crate on boot.
(cd TKAM && pnpm bundle-addons)
cargo build --manifest-path TKAM/src-tauri/Cargo.toml
