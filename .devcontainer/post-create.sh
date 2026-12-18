#!/usr/bin/env bash
set -uo pipefail

echo
echo "Claude isolated workspace is ready."
echo "Only the project folder is mounted from the host."

# Sanity checks: warn if host credentials leaked in via Dev Containers defaults.
warn=0
if [ -n "${SSH_AUTH_SOCK:-}" ]; then
  echo "WARNING: SSH agent is forwarded (SSH_AUTH_SOCK=$SSH_AUTH_SOCK)."
  warn=1
fi
if git config --get-all credential.helper 2>/dev/null | grep -q .; then
  echo "WARNING: a git credential helper is configured (host credentials may be forwarded)."
  warn=1
fi
if [ "$warn" = 1 ]; then
  echo "Set in HOST VS Code user settings:"
  echo '  "dev.containers.copyGitConfig": false,'
  echo '  "dev.containers.gitCredentialHelperConfigLocation": "none"'
  echo "and disable SSH agent forwarding, then rebuild the container."
fi
exit 0
