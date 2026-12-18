# claude-isolated-template

A reusable VS Code Dev Container starter that runs Claude Code inside a
container and mounts only the current project directory from the host.

## What this does

- Runs the Claude Code VS Code extension in the remote container.
- Mounts the opened project at `/workspace`.
- Does not mount your host home directory, SSH directory, cloud credentials,
  Docker socket, or other projects.
- Runs as the non-root `vscode` user, with passwordless sudo removed.
- Drops Linux capabilities and enables `no-new-privileges`.
- Installs Claude Code *managed settings*
  (`/etc/claude-code/managed-settings.json`, root-owned). Project or user
  settings cannot override them.
- Denies `Bash(git *)` through Claude Code permissions by default.
- Keeps Claude login/config in a per-project named Docker volume, so it
  survives container rebuilds.

## Required host VS Code settings (do this once)

By default the Dev Containers extension forwards host git config, git
credentials and your SSH agent into the container. Disable that in your
**host** VS Code user settings:

```json
"dev.containers.copyGitConfig": false,
"dev.containers.gitCredentialHelperConfigLocation": "none"
```

Also do not run an SSH agent that VS Code can forward. `post-create.sh`
prints a warning if it detects a forwarded agent or credential helper.

The `Bash(git *)` deny rule is a guardrail, not a boundary (a script can
still call git). Removing the credentials is what actually prevents pushes.

## Important security boundaries

This is meaningful isolation, not a zero-risk guarantee.

- The project directory is a host bind mount. Claude can read and modify
  everything in that project, and those changes are reflected on the host.
- Docker containers share the host kernel (on Linux) and depend on the Docker
  daemon and its configuration. Keep Docker and the host patched.
- The container has normal outbound network access by default. This is
  required for Claude authentication/API traffic and package installation,
  but it means data accessible inside the container could be sent out.
- The project itself may contain secrets. Do not put credentials in the
  workspace.
- Do not mount `/var/run/docker.sock`, your host home directory, SSH agent,
  browser profiles, cloud credential directories, or other sensitive paths.
- Claude Code's permission settings are not a substitute for OS/container
  isolation. Review any permission prompts carefully.
- Claude's built-in sandbox is not enabled: it needs bubblewrap and user
  namespaces, which conflict with `--cap-drop=ALL`. The container is the
  boundary.

For stronger isolation, use a disposable VM or a remote VM, and enforce
outbound network restrictions with a host firewall or controlled proxy.

## First-time setup

1. Install Docker Desktop (Windows/macOS) or Docker Engine (Linux).
2. Install VS Code.
3. Install the **Dev Containers** extension:
   https://marketplace.visualstudio.com/items?itemName=ms-vscode-remote.remote-containers
4. Apply the host VS Code settings above.
5. Copy the `.devcontainer/` folder into your project (see below).
6. Open that folder in VS Code.
7. Run `Dev Containers: Reopen in Container` from the Command Palette.
8. Wait for the image build and post-create setup to finish.
9. Open Claude Code inside the remote VS Code window and authenticate from
   inside the container.

## Starting a new project from this template

Copy **only the `.devcontainer/` folder** into the project. Do not copy this
README or `.gitignore`, so the project's own files are not overwritten.

```bash
cp -R /path/to/claude-isolated-template/.devcontainer my-project/
code my-project
```

On PowerShell:

```powershell
Copy-Item -Path .\claude-isolated-template\.devcontainer -Destination .\my-project -Recurse
code .\my-project
```

Then reopen the project in the container. Optionally copy `.gitattributes`
too: it forces LF endings on `*.sh`, since CRLF checkouts on Windows break
`post-create.sh`.

## Project-specific tools

Add dependencies to `.devcontainer/Dockerfile`, then rebuild using:

`Dev Containers: Rebuild Container`

Avoid solving missing tools by mounting host directories into the container.

## Performance on Windows

Bind mounts from Windows drives are slow for large repos (many small files,
e.g. `node_modules`). Keep the project on the WSL2 filesystem if this hurts.

## Git

Git is installed for normal development workflows, but Claude Code is configured
to deny Bash Git commands. You can use Git from your host VS Code UI or terminal.
Remember that the `.git` directory is inside the mounted project, so it is
visible to tools that can read project files. If you need Git metadata hidden
from Claude too, use a separate working copy without `.git` in the container.

## Optional stronger disposable-workspace pattern

This template uses a bind mount for convenience: edits in the container update
the host project immediately. For a more disposable workflow, use a named
Docker volume for `/workspace` and copy source into it before starting work.
That requires a separate import/export workflow and is intentionally not the
default here.

## Review before production use

This is a starter template, not a certified security product. Review the
Dockerfile, Dev Container configuration, image provenance, installed
extensions, Claude Code installer, network policy, and your organization's
security requirements before using it with sensitive code.
