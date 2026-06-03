# Ask DongFeng Agent

Ask DongFeng Agent is the integrated distribution path for [Ask DongFeng](https://github.com/fengluisobel/ask-dongfeng).

It installs or verifies Hermes Agent, installs the Ask DongFeng skill, checks discovery, and launches Hermes Desktop when available.

## Why This Repo Exists

`ask-dongfeng` is the lightweight skill repository.

`ask-dongfeng-agent` is the "fresh machine" path:

- install Hermes Agent
- install Ask DongFeng into the local Hermes skill tree
- verify that Hermes can discover the skill
- start Hermes CLI or Hermes Desktop GUI
- keep the integration separate from Hermes core until a stable upstream path is justified

## Current Status

This is an integration wrapper, not a Hermes fork.

The first useful version targets:

- Windows native PowerShell
- Windows + WSL2
- macOS/Linux shell
- Hermes Desktop via `hermes desktop`

## Quick Start

### Windows Native

Run PowerShell:

```powershell
irm https://raw.githubusercontent.com/fengluisobel/ask-dongfeng-agent/main/scripts/install.ps1 | iex
```

Then test:

```powershell
ask-dongfeng-agent-doctor
ask-dongfeng-agent-start
```

If the command shims are not on `PATH`, run from the cloned repo:

```powershell
.\scripts\doctor.ps1
.\scripts\start.ps1
```

Windows Hermes installs have used both `%USERPROFILE%\.hermes` and `%LOCALAPPDATA%\hermes` depending on installer/version. The scripts honor `HERMES_HOME` first, then detect an existing `%USERPROFILE%\.hermes`, then fall back to `%LOCALAPPDATA%\hermes`.

### Windows + WSL2

Run inside WSL:

```bash
curl -fsSL https://raw.githubusercontent.com/fengluisobel/ask-dongfeng-agent/main/scripts/install.sh | bash
ask-dongfeng-agent-doctor
ask-dongfeng-agent-start
```

### macOS / Linux

```bash
curl -fsSL https://raw.githubusercontent.com/fengluisobel/ask-dongfeng-agent/main/scripts/install.sh | bash
ask-dongfeng-agent-doctor
ask-dongfeng-agent-start
```

## What The Installer Does

1. Detects Hermes.
2. If Hermes is missing, runs the official Hermes installer.
3. Downloads or updates `fengluisobel/ask-dongfeng`.
4. Installs the skill into the local Hermes skill directory.
5. Runs a discovery check with `hermes skills list --source local --enabled-only`.
6. Adds small command shims:
   - `ask-dongfeng-agent-doctor`
   - `ask-dongfeng-agent-start`

## Start The GUI

Ask DongFeng Agent does not reimplement chat UI.

It uses the upstream Hermes Desktop app:

```bash
hermes desktop
```

The wrapper command:

```bash
ask-dongfeng-agent-start
```

tries `hermes desktop` first, then falls back to:

```bash
hermes chat --skills ask-dongfeng
```

## First Prompt

```text
Use Ask DongFeng in intent-to-spec mode.

Goal:
Build an open-source Hermes skill that turns fuzzy product ideas into reviewable MVP specs.

Output:
A concise DongFeng Packet with boundary, decision, control artifact, execution contract, human gates, and next action.
```

## Architecture

```text
Ask DongFeng Agent
  -> official Hermes installer
  -> local Hermes runtime
  -> Ask DongFeng skill package
  -> Hermes CLI / Hermes Desktop
```

Read [docs/architecture.md](./docs/architecture.md).

## Windows Notes

Windows is supported through two paths:

- Native Windows Hermes, installed under `%LOCALAPPDATA%\hermes`
- WSL2 Hermes, installed under `~/.hermes`

Native Windows is now supported by upstream Hermes, but shell quoting, path spaces, UTF-8 output, and GUI bootstrap are still common failure surfaces. The doctor script checks these explicitly.

Read [docs/windows-native.md](./docs/windows-native.md).

## GUI Roadmap

The near-term GUI strategy is:

- v0.1: launch upstream Hermes Desktop with Ask DongFeng installed
- v0.2: add DongFeng prompt templates and example packets
- v0.3: add a small launcher/onboarding UI if Hermes Desktop cannot expose enough entry points
- v0.4: consider upstream PR or desktop extension points

Read [docs/gui-roadmap.md](./docs/gui-roadmap.md).

## Boundaries

This repo does not yet:

- fork Hermes
- modify Hermes core
- ship a separate chat GUI
- bundle model provider credentials
- guarantee unattended long-task completion

Ask DongFeng improves control, drift detection, and review gates. It does not remove the need for human approval before irreversible or high-risk actions.

## Development

```bash
git clone https://github.com/fengluisobel/ask-dongfeng-agent.git
cd ask-dongfeng-agent
bash -n scripts/install.sh scripts/doctor.sh scripts/start.sh
pwsh -NoProfile -File scripts/doctor.ps1 -CheckOnly
```

## License

MIT
