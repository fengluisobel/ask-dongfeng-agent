# Ask DongFeng Agent

Ask DongFeng Agent 是 [Ask DongFeng](https://github.com/fengluisobel/ask-dongfeng) 的集成发行版入口。

它负责安装或检查 Hermes Agent、安装 Ask DongFeng skill、验证 Hermes 是否能发现该 skill，并在可用时启动 Hermes Desktop 图形界面。

## 这个仓库解决什么问题

`ask-dongfeng` 是轻量 skill 仓库。

`ask-dongfeng-agent` 是全新设备上的一键路径：

- 安装 Hermes Agent
- 把 Ask DongFeng 安装到本地 Hermes skill 目录
- 验证 Hermes 能发现 skill
- 启动 Hermes CLI 或 Hermes Desktop GUI
- 在稳定之前避免直接 fork 和修改 Hermes 核心

## 当前状态

这是集成包装层，不是 Hermes fork。

第一版目标支持：

- Windows 原生 PowerShell
- Windows + WSL2
- macOS/Linux shell
- 通过 `hermes desktop` 使用 Hermes Desktop

## 快速开始

### Windows 原生

在 PowerShell 中运行：

```powershell
irm https://raw.githubusercontent.com/fengluisobel/ask-dongfeng-agent/main/scripts/install.ps1 | iex
```

然后测试：

```powershell
ask-dongfeng-agent-doctor
ask-dongfeng-agent-start
```

如果命令还没有进入 `PATH`，可以在克隆后的仓库里运行：

```powershell
.\scripts\doctor.ps1
.\scripts\start.ps1
```

Windows Hermes 不同安装方式可能使用 `%USERPROFILE%\.hermes` 或 `%LOCALAPPDATA%\hermes`。脚本会优先使用 `HERMES_HOME`，然后探测已有的 `%USERPROFILE%\.hermes`，最后回退到 `%LOCALAPPDATA%\hermes`。

### Windows + WSL2

在 WSL 中运行：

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

## 安装器做什么

1. 检测 Hermes。
2. 如果没有 Hermes，运行官方 Hermes 安装器。
3. 下载或更新 `fengluisobel/ask-dongfeng`。
4. 把 skill 安装到本地 Hermes skill 目录。
5. 运行 `hermes skills list --source local --enabled-only` 做发现检查。
6. 添加两个小命令：
   - `ask-dongfeng-agent-doctor`
   - `ask-dongfeng-agent-start`

## 启动图形界面

Ask DongFeng Agent 不重新实现聊天 UI。

它优先使用上游 Hermes Desktop：

```bash
hermes desktop
```

包装命令：

```bash
ask-dongfeng-agent-start
```

会先尝试 `hermes desktop`，失败后回退到：

```bash
hermes chat --skills ask-dongfeng
```

## 第一个 Prompt

```text
Use Ask DongFeng in intent-to-spec mode.

Goal:
Build an open-source Hermes skill that turns fuzzy product ideas into reviewable MVP specs.

Output:
A concise DongFeng Packet with boundary, decision, control artifact, execution contract, human gates, and next action.
```

## 边界

这个仓库暂时不做：

- fork Hermes
- 修改 Hermes 核心
- 单独实现聊天 GUI
- 捆绑模型 provider 密钥
- 保证长任务完全无人值守成功

Ask DongFeng 的作用是提升控制闭环、漂移检测和审查门槛。它不能取消高风险动作前的人类确认。

## License

MIT
