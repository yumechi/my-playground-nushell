FROM docker.io/library/debian:bookworm-slim

# Install dependencies and nushell
RUN apt-get update && apt-get install -y \
    curl \
    wget \
    git \
    busybox \
    procps \
    && rm -rf /var/lib/apt/lists/*

# Install nushell
RUN wget https://github.com/nushell/nushell/releases/download/0.101.0/nu-0.101.0-x86_64-unknown-linux-gnu.tar.gz \
    && tar -xzf nu-0.101.0-x86_64-unknown-linux-gnu.tar.gz \
    && mv nu-0.101.0-x86_64-unknown-linux-gnu/nu /usr/local/bin/ \
    && rm -rf nu-0.101.0-x86_64-unknown-linux-gnu* \
    && chmod +x /usr/local/bin/nu

WORKDIR /workspace

# Copy sample scripts
COPY scripts/ /workspace/scripts/

ENTRYPOINT ["/usr/local/bin/nu"]
