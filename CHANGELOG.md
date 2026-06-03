# Changelog

## v0.1.0

Initial public integration release.

Added:

- Windows PowerShell installer, doctor, and start scripts.
- macOS/Linux/WSL installer, doctor, and start scripts.
- Hermes Desktop launch wrapper with CLI fallback.
- Ask DongFeng skill install into the local Hermes skill tree.
- CI syntax checks for shell and PowerShell scripts.
- English and Chinese README files.
- Architecture, Windows native, GUI roadmap, and release plan docs.
- GitHub issue templates for install bugs and GUI/onboarding feedback.

Known boundaries:

- This is not a Hermes fork.
- The GUI path uses upstream `hermes desktop`.
- Native Windows Hermes home may be `%USERPROFILE%\.hermes` or `%LOCALAPPDATA%\hermes` depending on install history/version.
- Long-running tasks still need human review gates for irreversible or high-risk actions.

