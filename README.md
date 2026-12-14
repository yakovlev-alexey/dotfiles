# dotfiles

Personal dotfiles for macOS and WSL. This repository is the source of truth; live configs in the home directory are treated as the generated/runtime layer.

## Quick Start

```bash
git clone --recursive <repo-url> ~/Repos/dotfiles
cd ~/Repos/dotfiles
./scripts/personal setup
./install --profile macos
```

For WSL:

```bash
git clone --recursive <repo-url> ~/Repos/dotfiles
cd ~/Repos/dotfiles
PERSONAL_BACKEND=file ./scripts/personal setup
./install --profile wsl
chsh -s "$(command -v zsh)"
```

## Managed

- shell: `zsh`, fallback `bash`, shared aliases/functions;
- nvm: auto-switch Node version from `.nvmrc` on `cd` (`shell/nvm-auto.zsh` / `shell/nvm-auto.sh`);
- prompt: Starship with managed `~/.config/starship.toml`;
- Git: shared `.gitconfig` plus generated `~/.gitconfig.local` from `scripts/personal`;
- Codex/OpenCode skills through the shared `~/.agents/skills` layer;
- VS Code settings, macOS keybindings, and extension list from `config/editor/`;
- MCP registry from `ai/mcp.json`, with generated client-specific configs;
- agent instruction files are generated from `ai/instructions/*.md`: `AGENTS.md` for shared agent, Codex, and OpenCode directories;
- agent hooks are generated from `ai/hooks/policies/guards/*` into Codex, Claude Code, and OpenCode native hook surfaces;
- Homebrew inventory for macOS, including `uv`, `podman`, `openjdk@17`, and desktop apps (Brave, Miro, OBS, Ollama, Podman Desktop, Telegram, Zoom);
- WSL package bootstrap with Ubuntu/Debian analogs for the Homebrew inventory, plus `nvm`, LTS Node.js, `pnpm`, `uv`, and Starship;
- Windows agent projection from WSL into the Windows user profile for generated instructions, skills, and local plugin metadata.

## Not Managed

Secrets, tokens, history, sessions, sqlite files, app caches, `node_modules`, `~/.ssh` private keys, `.arc`/`.ya` runtime state, Codex worktrees, and runtime/cache directories are not committed or linked.

## Common Commands

```bash
./install --profile macos
./install --sync-only
./scripts/build-agents-md
./scripts/install-skills
./scripts/install-agent-hooks
./scripts/install-uv
./scripts/install-telegram-mcp
./scripts/install-mcp
./scripts/install-editor-extensions
./scripts/install-wsl-packages
bash ./scripts/install-windows-agent-projection
./scripts/install-git-hooks
./scripts/check
./scripts/check-links
```

If the repository was cloned without submodules, initialize them before installing:

```bash
git submodule update --init --recursive
```

`./install` installs repository git hooks and runs `./scripts/check-links` after a normal installation. `./install --check` runs both repository static checks and live symlink checks. Git hooks rerun the link check after pull/merge or branch checkout when managed link sources have changed.

## VS Code

The macOS profile links `config/vorssaint/settings.plist` to `~/.config/vorssaint/settings.plist`. Vorssaint reads the managed feature settings and shortcuts at launch. Restart it after editing the file, and grant macOS permissions on each Mac as prompted. Merge any existing local settings file before linking. The profile assigns Control-Space to Command Bar and disables the two global Spotlight shortcuts. Spotlight indexing stays enabled.

The macOS profile binds `Cmd+I` to Chat: Open Chat (Agent Mode). If VS Code already has a user keybindings file, keep a copy and merge your bindings before replacing it with the managed link.

Install the Arc integration from the [internal VS Code setup guide](https://docs.yandex-team.ru/devtools/intro/quick-start-guide#vscode-plugin-setup). It is distributed as a VSIX. The editor configuration uses `code --wait` for Arc. On WSL, normal VS Code Remote development uses the Windows VS Code client.

## Adding a New MCP

1. Add the server to `ai/mcp.json`.
2. If secrets are required, add the variable name to `personal.required`.
3. Run `./scripts/install-mcp`.
4. Verify with `./scripts/check`.

## Adding a New Skill

Use dotfiles as the source of truth; do not install directly into `~/.codex/skills` as the only change.

- public personal skill: place it in `~/Repos/skills/<name>/SKILL.md` and publish it to the public skills repository;
- dotfiles-owned skill: place it in `ai/skills/<name>/SKILL.md`;
- external/local source: add an entry to `ai/skills.json`;
- official third-party skill: prefer the upstream project repo that owns the tool, then add `"<owner>/<repo>": "<skill-name>"` to `ai/skills.json`.

`ai/skills.json` selects which public personal skills to install from the remote skills repository.
Use `ai/skills` for skills that should live with this dotfiles setup.

For external skills, first verify the exact skill name and path. Good checks:

```bash
pnpx skills add https://github.com/<owner>/<repo> --list
gh api repos/<owner>/<repo>/contents/skills/<skill-name>/SKILL.md --jq '.html_url'
```

Registry examples:

```json
{
  "yakovlev-alexey/skills": ["facilitation-planning", "facilitation-review"],
  "owner/repo": "skill-name",
  "owner/monorepo": ["skill-a", "skill-b"],
  "/absolute/local/skills": "local-skill"
}
```

Then:

```bash
./scripts/install-skills
test -f ~/.agents/skills/<skill-name>/SKILL.md
test -L ~/.codex/skills/<skill-name>
./scripts/check
```

## Agent Instructions

Agent instructions are not stored separately for each client. The canonical source is `ai/instructions/*.md`. The `./scripts/build-agents-md` script builds an inline `AGENTS.md` for `~/.agents/AGENTS.md`, `~/.codex/AGENTS.md`, and `~/.config/opencode/AGENTS.md`.

## Agent Hooks

Agent hooks are defined as vertical policy folders, for example `ai/hooks/policies/guards/<hook-id>/`. Each hook owns its manifest, handler script, and tests. Run `./scripts/install-agent-hooks` to render enabled hooks into native hook config for Codex, Claude Code, and OpenCode.

The `wide-search-guard` blocks broad `rg`/`grep`/`ugrep` searches in `$HOME` and Arcadia roots. For an explicit broad inventory requested by the user, prefix the command with `AGENT_HOOK_ALLOW_WIDE_SEARCH=1`.

## Windows Agents From WSL

On WSL, `./install --profile wsl` also runs `bash ./scripts/install-windows-agent-projection` when Windows interop is available. This copies generated agent runtime files into the Windows user profile:

```text
C:\Users\<you>\.agents
C:\Users\<you>\.codex
C:\Users\<you>\.config\opencode
```

The projection copies generated instructions, skills, and local plugin metadata. It deliberately does not copy generated MCP/client config files because WSL configs can contain Linux commands and paths that are not valid for Windows-native agent processes.

For Codex Desktop on Windows, configure the app itself to run the agent in WSL: Settings -> Agent -> WSL, then restart the app. The integrated terminal is configured separately; choose WSL there too if you want new terminal sessions to open in Ubuntu. If multiple WSL distributions are installed, make Ubuntu the default from PowerShell:

```powershell
wsl -l -v
wsl --set-default Ubuntu
```

If Windows Terminal opens Ubuntu with `bash`, change the Ubuntu login shell from an interactive Ubuntu terminal:

```bash
chsh -s "$(command -v zsh)"
```

Then restart the distribution from PowerShell:

```powershell
wsl --terminate Ubuntu
```
