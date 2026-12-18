FROM mcr.microsoft.com/devcontainers/base:ubuntu

# Keep the image intentionally small. Add project-specific tools in a
# derived Dockerfile or a project-specific feature, rather than mounting
# host toolchains or credentials into the container.
USER root

RUN apt-get update \
    && apt-get install -y --no-install-recommends \
       ca-certificates \
       curl \
       git \
       build-essential \
    && rm -rf /var/lib/apt/lists/* \
    # No passwordless sudo for the non-root user.
    && rm -f /etc/sudoers.d/vscode

# Managed settings: root-owned, highest precedence. Project or user settings
# (including a dropped-in project's .claude/settings.json) cannot override them.
COPY managed-settings.json /etc/claude-code/managed-settings.json
RUN chmod 0644 /etc/claude-code/managed-settings.json

# Install Claude Code in the container, not on the host.
# The installer is maintained by Anthropic; review it before use in
# environments with stricter software-supply-chain requirements.
# Pin a version for reproducible builds: `bash -s -- <version>`.
USER vscode
RUN mkdir -p /home/vscode/.claude \
    && curl -fsSL https://claude.ai/install.sh | bash

WORKDIR /workspace
