# Architecture

Ask DongFeng Agent is an integration distribution, not a Hermes fork.

## Components

```text
installer scripts
  -> official Hermes installer
  -> local Hermes runtime
  -> Ask DongFeng skill repo clone
  -> local Hermes skill tree
  -> Hermes CLI / Hermes Desktop
```

## Why Not Fork Hermes First

Hermes is moving quickly and already ships:

- native Windows installer
- Linux/macOS/WSL installer
- Electron Desktop app
- Tauri bootstrap installer
- skill discovery and local skill directories

Forking Hermes now would create maintenance work before Ask DongFeng has proven that it needs core changes.

## Integration Boundary

Ask DongFeng Agent owns:

- install flow
- skill sync
- local discovery checks
- GUI launch wrapper
- first-run guidance
- issue reports for Ask DongFeng integration failures

Hermes owns:

- model providers
- tools
- skills runtime
- chat loop
- Desktop app
- gateway
- memory
- updates

## Install Targets

### Windows Native

Expected Hermes home:

```text
%LOCALAPPDATA%\hermes
```

Ask DongFeng skill path:

```text
%LOCALAPPDATA%\hermes\skills\software-development\ask-dongfeng
```

### macOS / Linux / WSL

Expected Hermes home:

```text
~/.hermes
```

Ask DongFeng skill path:

```text
~/.hermes/skills/software-development/ask-dongfeng
```

## GUI Strategy

Use upstream Hermes Desktop first:

```bash
hermes desktop
```

Do not create a separate chat GUI until one of these becomes true:

- Hermes Desktop cannot expose skill-first onboarding.
- Users need a DongFeng packet editor that is not well served by chat.
- We need visual validation of control artifacts.
- A desktop extension or upstream PR path is accepted.

## Failure Surfaces

Common integration failures:

- Hermes missing from `PATH`.
- Native Windows install and WSL install are both present, but the wrong one is being called.
- Skill was copied into Windows Hermes home while the user runs WSL Hermes, or the reverse.
- Directory paths contain spaces and shell quoting breaks.
- Hermes is installed but the configured provider/model cannot run live prompts.
- Desktop command is unavailable in older Hermes versions.

The doctor scripts should catch the first four. Provider/model failures remain Hermes setup issues.

