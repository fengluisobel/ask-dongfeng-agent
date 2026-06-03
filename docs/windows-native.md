# Windows Native Notes

Windows matters because many new users will try the project from PowerShell instead of WSL.

## Supported Paths

Ask DongFeng Agent supports two Windows paths:

- Native Windows Hermes
- WSL2 Hermes

They are separate environments. Installing the skill in one does not make it available in the other.

## Native Windows

Native Windows Hermes usually lives under:

```text
%LOCALAPPDATA%\hermes
```

Use:

```powershell
.\scripts\install.ps1
.\scripts\doctor.ps1
.\scripts\start.ps1
```

## WSL2

WSL Hermes usually lives under:

```text
~/.hermes
```

Use inside WSL:

```bash
./scripts/install.sh
./scripts/doctor.sh
./scripts/start.sh
```

## Do Not Mix Paths

If this works:

```powershell
wsl hermes --version
```

that only proves WSL Hermes exists. It does not prove native Windows Hermes exists.

If this works:

```powershell
hermes --version
```

that proves native Windows Hermes exists from PowerShell.

## Common Problems

### Skill Not Listed

Run:

```powershell
hermes skills list --source local --enabled-only
```

If `ask-dongfeng` is missing, the skill was probably installed into the wrong Hermes home.

### Desktop Fails

Run:

```powershell
hermes desktop
```

If that fails, first update Hermes:

```powershell
hermes update
```

Then retry:

```powershell
.\scripts\start.ps1 -Desktop
```

### PowerShell Quoting

For one-shot prompts, prefer:

```powershell
.\scripts\start.ps1 -Cli -Prompt "Use Ask DongFeng in intent-to-spec mode: ..."
```

Avoid deeply nested quotes when calling WSL from PowerShell.

## Recommendation

For new Windows users:

1. Try native Windows first.
2. If native Desktop or terminal behavior is unstable, use WSL2.
3. Keep one environment as the primary Hermes environment to avoid duplicate skill installs.

