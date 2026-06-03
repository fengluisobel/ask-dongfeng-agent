#!/usr/bin/env bash
set -euo pipefail

usage() {
  cat <<'EOF'
Install Hermes Agent and Ask DongFeng on macOS, Linux, or WSL2.

Usage:
  scripts/install.sh [--skip-hermes] [--skip-shims]

Options:
  --skip-hermes  Do not install Hermes if it is missing.
  --skip-shims   Do not install ask-dongfeng-agent command shims.

Environment:
  HERMES_HOME              Defaults to "$HOME/.hermes".
  ASK_DONGFENG_AGENT_DIR   Defaults to "$HERMES_HOME/ask-dongfeng-agent".
  ASK_DONGFENG_DIR         Defaults to "$HERMES_HOME/ask-dongfeng".
EOF
}

skip_hermes=0
skip_shims=0

while [ "$#" -gt 0 ]; do
  case "$1" in
    --skip-hermes)
      skip_hermes=1
      ;;
    --skip-shims)
      skip_shims=1
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      echo "Unknown option: $1" >&2
      usage >&2
      exit 2
      ;;
  esac
  shift
done

hermes_home="${HERMES_HOME:-$HOME/.hermes}"
agent_dir="${ASK_DONGFENG_AGENT_DIR:-$hermes_home/ask-dongfeng-agent}"
ask_dir="${ASK_DONGFENG_DIR:-$hermes_home/ask-dongfeng}"
skill_home="$hermes_home/skills/software-development/ask-dongfeng"
bin_dir="$HOME/.local/bin"

need_cmd() {
  if ! command -v "$1" >/dev/null 2>&1; then
    echo "Missing required command: $1" >&2
    return 1
  fi
}

sync_github_repo() {
  local repo="$1"
  local target="$2"
  local archive_name="$3"
  local parent
  parent="$(dirname "$target")"
  mkdir -p "$parent"

  if command -v git >/dev/null 2>&1; then
    if [ -d "$target/.git" ]; then
      git -C "$target" pull --ff-only 2>&1
    elif [ -e "$target" ]; then
      echo "Target exists but is not a Git repo: $target" >&2
      echo "Move it aside or set a different target directory." >&2
      exit 1
    else
      git clone "https://github.com/$repo.git" "$target" 2>&1
    fi
    return
  fi

  need_cmd curl
  need_cmd tar

  if [ -e "$target" ]; then
    echo "Target exists and git is unavailable, so refusing to overwrite: $target" >&2
    exit 1
  fi

  tmp_dir="$(mktemp -d)"
  curl -fsSL "https://github.com/$repo/archive/refs/heads/main.tar.gz" | tar -xz -C "$tmp_dir"
  mv "$tmp_dir/$archive_name-main" "$target"
  rm -rf "$tmp_dir"
}

if ! command -v hermes >/dev/null 2>&1; then
  if [ "$skip_hermes" -eq 1 ]; then
    echo "Hermes is missing and --skip-hermes was set." >&2
    exit 1
  fi
  need_cmd curl
  echo "Installing Hermes Agent with the official installer..."
  curl -fsSL https://raw.githubusercontent.com/NousResearch/hermes-agent/main/scripts/install.sh | bash
else
  echo "Hermes detected: $(command -v hermes)"
fi

repo_root=""
if [ -n "${BASH_SOURCE[0]:-}" ]; then
  script_dir="$(CDPATH= cd -- "$(dirname -- "${BASH_SOURCE[0]}")" 2>/dev/null && pwd || true)"
  if [ -n "$script_dir" ] && [ -f "$script_dir/doctor.sh" ] && [ -f "$script_dir/start.sh" ]; then
    repo_root="$(CDPATH= cd -- "$script_dir/.." && pwd)"
  fi
fi

if [ -z "$repo_root" ]; then
  echo "Bootstrapping Ask DongFeng Agent repo: $agent_dir"
  sync_github_repo "fengluisobel/ask-dongfeng-agent" "$agent_dir" "ask-dongfeng-agent"
  repo_root="$agent_dir"
fi

chmod +x "$repo_root/scripts/"*.sh 2>/dev/null || true

if [ -d "$ask_dir/.git" ]; then
  echo "Updating Ask DongFeng skill repo: $ask_dir"
  if command -v git >/dev/null 2>&1; then
    git -C "$ask_dir" pull --ff-only 2>&1
  else
    echo "Ask DongFeng repo exists but git is unavailable: $ask_dir" >&2
    exit 1
  fi
else
  echo "Cloning Ask DongFeng skill repo: $ask_dir"
  sync_github_repo "fengluisobel/ask-dongfeng" "$ask_dir" "ask-dongfeng"
fi

echo "Installing Ask DongFeng skill to: $skill_home"
mkdir -p "$skill_home"
cp -a "$ask_dir/SKILL.md" "$ask_dir/references" "$ask_dir/scripts" "$ask_dir/agents" "$skill_home/"

if [ "$skip_shims" -eq 0 ]; then
  mkdir -p "$bin_dir"
  cat > "$bin_dir/ask-dongfeng-agent-doctor" <<EOF
#!/usr/bin/env bash
exec bash "$repo_root/scripts/doctor.sh" "\$@"
EOF
  cat > "$bin_dir/ask-dongfeng-agent-start" <<EOF
#!/usr/bin/env bash
exec bash "$repo_root/scripts/start.sh" "\$@"
EOF
  chmod +x "$bin_dir/ask-dongfeng-agent-doctor" "$bin_dir/ask-dongfeng-agent-start"
  echo "Installed command shims to: $bin_dir"
fi

bash "$repo_root/scripts/doctor.sh"

echo
echo "Ask DongFeng Agent installed."
echo "Start GUI or CLI with:"
echo "  ask-dongfeng-agent-start"
