#!/usr/bin/env bash
# Runs after the image exists and Cursor has cloned the repo. Keep it idempotent:
# it may run on top of a previous Build's disk.
set -euo pipefail

cd "$(dirname "${BASH_SOURCE[0]}")/.."

# Dependencies. --frozen-lockfile fails if the lockfiles are out of date.
(cd TKAM && pnpm install --frozen-lockfile)
(cd Web && pnpm install --frozen-lockfile)

# Crates for the Tauri app.
cargo fetch --manifest-path TKAM/src-tauri/Cargo.toml

# Tauri checks its bundled Outputs/ resource at compile time. Bundle the addons, then
# compile the debug app so the first `tauri dev` reuses it instead of building every crate on boot.
(cd TKAM && pnpm bundle-addons)
cargo build --manifest-path TKAM/src-tauri/Cargo.toml
