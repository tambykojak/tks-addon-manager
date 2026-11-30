#!/usr/bin/env bash
# Disk state for a cloud-agent build. Idempotent. Does not start app processes.
set -euo pipefail

cd "$(dirname "${BASH_SOURCE[0]}")/.."

if [ "$(id -u)" -eq 0 ]; then
  SUDO=()
else
  SUDO=(sudo)
fi

export DEBIAN_FRONTEND=noninteractive

"${SUDO[@]}" apt-get update
"${SUDO[@]}" apt-get install -y --no-install-recommends \
  build-essential \
  ca-certificates \
  curl \
  file \
  gnupg \
  libayatana-appindicator3-dev \
  librsvg2-dev \
  libssl-dev \
  libwebkit2gtk-4.1-dev \
  libxdo-dev \
  pkg-config \
  rsync \
  unzip

# Node 20 matches the TKAM build workflow. pnpm 12.23.0 is the version both apps pin.
if ! command -v node >/dev/null 2>&1 || [ "$(node -p 'process.versions.node.split(".")[0]')" != "20" ]; then
  "${SUDO[@]}" install -m 0755 -d /etc/apt/keyrings
  curl -fsSL https://deb.nodesource.com/gpgkey/nodesource-repo.gpg.key \
    | gpg --dearmor \
    | "${SUDO[@]}" tee /etc/apt/keyrings/nodesource.gpg >/dev/null
  echo "deb [signed-by=/etc/apt/keyrings/nodesource.gpg] https://deb.nodesource.com/node_20.x nodistro main" \
    | "${SUDO[@]}" tee /etc/apt/sources.list.d/nodesource.list >/dev/null
  "${SUDO[@]}" apt-get update
  "${SUDO[@]}" apt-get install -y --no-install-recommends nodejs
fi

export COREPACK_HOME=/usr/local/share/corepack
export COREPACK_INTEGRITY_KEYS=0
"${SUDO[@]}" install -m 0755 -d "$COREPACK_HOME"
"${SUDO[@]}" corepack enable
"${SUDO[@]}" corepack prepare pnpm@12.23.0 --activate
"${SUDO[@]}" chmod -R a+rwX "$COREPACK_HOME"

if [ ! -x "$HOME/.cargo/bin/rustup" ]; then
  curl -fsSL https://sh.rustup.rs | sh -s -- -y --profile minimal --default-toolchain stable --component clippy,rustfmt
fi
# shellcheck disable=SC1091
source "$HOME/.cargo/env"
rustup default stable
rustup component add clippy rustfmt
for bin in "$HOME/.cargo/bin/"*; do
  "${SUDO[@]}" ln -sfn "$bin" "/usr/local/bin/$(basename "$bin")"
done

(cd TKAM && pnpm install --frozen-lockfile)
(cd Web && pnpm install --frozen-lockfile)
cargo fetch --manifest-path TKAM/src-tauri/Cargo.toml

# Tauri checks the bundled Outputs/ resource at compile time.
(cd TKAM && pnpm bundle-addons)
cargo build --manifest-path TKAM/src-tauri/Cargo.toml
