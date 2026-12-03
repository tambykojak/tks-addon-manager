FROM public.ecr.aws/k0i0n2g5/cursorenvironments/universal:default-8e764ce

# The image ends as ubuntu. The desktop config and toolchains are written as root.
USER root

# Solid desktop color from the repository name. See xfce4-desktop.xml.
COPY xfce4-desktop.xml /etc/xdg/xfce4/xfconf/xfce-perchannel-xml/xfce4-desktop.xml

# OS packages: Tauri's Linux prerequisites (WebKitGTK, GTK tray, SSL, xdo) from
# https://v2.tauri.app/start/prerequisites/, plus rsync, which Scripts/wowf-addons-build.sh uses.
RUN apt-get update \
    && apt-get install -y --no-install-recommends \
        build-essential \
        ca-certificates \
        curl \
        file \
        gnupg \
        libayatana-appindicator3-dev \
        libssl-dev \
        libwebkit2gtk-4.1-dev \
        libxdo-dev \
        librsvg2-dev \
        pkg-config \
        rsync \
        wget \
        xdg-utils \
        xdotool \
    && rm -rf /var/lib/apt/lists/*

# Node 20, the version .github/workflows/tkam-build.yml sets for TKAM.
RUN mkdir -p /etc/apt/keyrings \
    && curl -fsSL https://deb.nodesource.com/gpgkey/nodesource-repo.gpg.key \
        | gpg --dearmor -o /etc/apt/keyrings/nodesource.gpg \
    && echo "deb [signed-by=/etc/apt/keyrings/nodesource.gpg] https://deb.nodesource.com/node_20.x nodistro main" \
        > /etc/apt/sources.list.d/nodesource.list \
    && apt-get update \
    && apt-get install -y --no-install-recommends nodejs \
    && rm -rf /var/lib/apt/lists/*

# pnpm 12.23.0, the version pinned by packageManager in TKAM/package.json and Web/package.json.
# Corepack's cache lives in a shared directory. `pnpm --version` makes pnpm download its native
# binary now, as root, so no runtime download is needed. Then the cache is handed to ubuntu,
# because the install step runs as ubuntu and would otherwise hit EACCES on the root-owned cache.
ENV COREPACK_HOME=/usr/local/share/corepack
RUN corepack enable \
    && corepack prepare pnpm@12.23.0 --activate \
    && pnpm --version \
    && chown -R ubuntu:ubuntu /usr/local/share/corepack

# Rust stable, the toolchain .github/workflows/tkam-build.yml installs. The repo pins no version.
# Owned by ubuntu so cargo can write its registry cache during install and dev.
ENV RUSTUP_HOME=/usr/local/rustup \
    CARGO_HOME=/usr/local/cargo \
    PATH=/usr/local/cargo/bin:$PATH
RUN curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs \
        | sh -s -- -y --profile minimal --default-toolchain stable \
    && chown -R ubuntu:ubuntu /usr/local/cargo /usr/local/rustup

USER ubuntu
WORKDIR /home/ubuntu
