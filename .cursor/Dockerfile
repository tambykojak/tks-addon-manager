FROM public.ecr.aws/k0i0n2g5/cursorenvironments/universal:default-8e764ce

# The image ends as ubuntu. The desktop config and toolchains are written as root.
USER root

# Solid desktop color from the repository name. See xfce4-desktop.xml.
COPY xfce4-desktop.xml /etc/xdg/xfce4/xfconf/xfce-perchannel-xml/xfce4-desktop.xml

# WebKitGTK for Tauri 2, and rsync for the addon build scripts.
# curl, git, gnupg, and the compiler toolchain are already in the universal image.
RUN apt-get update \
  && DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
    libayatana-appindicator3-dev \
    librsvg2-dev \
    libssl-dev \
    libwebkit2gtk-4.1-dev \
    libxdo-dev \
    rsync \
  && rm -rf /var/lib/apt/lists/*

# Node 20 matches .github/workflows/tkam-build.yml.
# pnpm 12.23.0 is the packageManager in TKAM/package.json and Web/package.json.
ENV COREPACK_HOME=/usr/local/share/corepack
ENV COREPACK_INTEGRITY_KEYS=0
RUN install -m 0755 -d /etc/apt/keyrings \
  && curl -fsSL https://deb.nodesource.com/gpgkey/nodesource-repo.gpg.key \
    | gpg --dearmor -o /etc/apt/keyrings/nodesource.gpg \
  && echo "deb [signed-by=/etc/apt/keyrings/nodesource.gpg] https://deb.nodesource.com/node_20.x nodistro main" \
    > /etc/apt/sources.list.d/nodesource.list \
  && apt-get update \
  && DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends nodejs \
  && rm -rf /var/lib/apt/lists/* \
  && install -m 0755 -d "$COREPACK_HOME" \
  && corepack enable \
  && corepack prepare pnpm@12.23.0 --activate \
  && chmod -R a+rwX "$COREPACK_HOME"

# Rust stable matches dtolnay/rust-toolchain@stable in the TKAM workflow.
USER ubuntu
ENV PATH="/home/ubuntu/.cargo/bin:${PATH}"
WORKDIR /home/ubuntu
RUN curl --proto '=https' --tlsv1.2 -fsSL https://sh.rustup.rs \
    | sh -s -- -y --profile minimal --default-toolchain stable
