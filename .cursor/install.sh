#!/usr/bin/env bash
# Disk state for a cloud-agent build. Idempotent. Does not start app processes.
set -euo pipefail

cd "$(dirname "${BASH_SOURCE[0]}")/.."

if [ -f "$HOME/.cargo/env" ]; then
  # shellcheck disable=SC1091
  source "$HOME/.cargo/env"
fi

(cd TKAM && pnpm install --frozen-lockfile)
(cd Web && pnpm install --frozen-lockfile)
cargo fetch --manifest-path TKAM/src-tauri/Cargo.toml

# Tauri checks the bundled Outputs/ resource at compile time.
(cd TKAM && pnpm bundle-addons)
cargo build --manifest-path TKAM/src-tauri/Cargo.toml
