# GUI Roadmap

Ask DongFeng Agent should make Ask DongFeng easy to start without creating an unnecessary GUI fork.

## v0.1: Wrapper

Use upstream Hermes Desktop:

```bash
hermes desktop
```

Deliver:

- installer
- doctor
- GUI start wrapper
- first prompt
- Windows native and WSL guidance

## v0.2: Skill-First Onboarding

Add:

- starter prompt templates
- examples linked from README
- "first DongFeng Packet" tutorial
- screenshot or transcript of Hermes Desktop using Ask DongFeng

This can still live in docs/scripts.

## v0.3: DongFeng Launcher

If users struggle to start with the right prompt, add a small launcher UI.

Possible shape:

- Tauri or Electron app
- buttons for operating modes
- prompt composer
- launch Hermes Desktop or CLI with generated prompt

This should still avoid reimplementing Hermes chat.

## v0.4: Desktop Integration

If the workflow proves useful, pursue one of:

- upstream PR to Hermes Desktop
- Hermes plugin/extension point if available
- maintained fork only if upstream integration is blocked and demand is clear

## Non-Goals

- separate model provider management
- separate memory system
- separate chat runtime
- replacing Hermes Desktop before proving need

