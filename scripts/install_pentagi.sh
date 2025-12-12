#!/usr/bin/env bash
set -euo pipefail

# Install and launch PentAGI using the official installer.
# Target directory is fixed to /home/kali/github-tools/pentagi per requirements.

TARGET_DIR="/home/kali/github-tools/pentagi"

info() { printf "[INFO] %s\n" "$*"; }
warn() { printf "[WARN] %s\n" "$*" >&2; }
error() { printf "[ERROR] %s\n" "$*" >&2; exit 1; }

# Detect architecture/OS for download URL
ARCH=$(uname -m)
case "$ARCH" in
  x86_64|amd64) ARCH_DIR="amd64" ;;
  aarch64|arm64) ARCH_DIR="arm64" ;;
  *) error "Unsupported architecture: $ARCH" ;;
esac

OS=$(uname -s | tr '[:upper:]' '[:lower:]')
case "$OS" in
  linux) OS_DIR="linux" ;;
  darwin) OS_DIR="darwin" ;;
  *) error "Unsupported OS: $OS" ;;
esac

DOWNLOAD_URL="https://pentagi.com/downloads/${OS_DIR}/${ARCH_DIR}/installer-latest.zip"

MISSING_DEPS=()
for cmd in docker unzip wget; do
  if ! command -v "$cmd" >/dev/null 2>&1; then
    MISSING_DEPS+=("$cmd")
  fi
done

install_missing_deps() {
  # Attempt automatic install on Debian-based systems when possible.
  if ! command -v apt-get >/dev/null 2>&1; then
    return 1
  fi

  local prefix=""
  if [ "$(id -u)" -ne 0 ]; then
    if command -v sudo >/dev/null 2>&1; then
      prefix="sudo "
    else
      return 1
    fi
  fi

  warn "嘗試以 ${prefix:-(root)} 安裝缺少的套件：${MISSING_DEPS[*]}"

  local packages=()
  for dep in "${MISSING_DEPS[@]}"; do
    if [ "$dep" = "docker" ]; then
      packages+=("docker.io")
    else
      packages+=("$dep")
    fi
  done

  local install_cmd=(apt-get install -y "${packages[@]}")
  if [ -n "$prefix" ]; then
    install_cmd=($prefix "${install_cmd[@]}")
  fi

  if ! ${prefix}apt-get update -y >/dev/null; then
    return 1
  fi

  if ! env DEBIAN_FRONTEND=noninteractive "${install_cmd[@]}" >/dev/null; then
    return 1
  fi
}

if [ ${#MISSING_DEPS[@]} -ne 0 ]; then
  if ! install_missing_deps; then
    warn "缺少依賴：${MISSING_DEPS[*]}，請先安裝後再執行腳本。"
    warn "建議指令：apt update && apt install -y docker.io unzip wget"
    exit 1
  fi
fi

# Always prefer sudo when not root; error if sudo missing.
SUDO_PREFIX=""
if [ "$(id -u)" -ne 0 ]; then
  if command -v sudo >/dev/null 2>&1; then
    SUDO_PREFIX="sudo"
  else
    error "sudo is required to run the PentAGI installer as a non-root user. Please install sudo or rerun as root."
  fi
fi

if [ -z "$SUDO_PREFIX" ]; then
  info "Running installer as root user without sudo."
else
  info "Installer will run with sudo to access Docker."
fi

ensure_docker_running() {
  if $SUDO_PREFIX docker info >/dev/null 2>&1; then
    info "Docker already running."
    return
  fi

  warn "Docker 未啟動，嘗試以 $SUDO_PREFIX systemctl start docker 啟動。"
  if $SUDO_PREFIX systemctl start docker >/dev/null 2>&1 || $SUDO_PREFIX service docker start >/dev/null 2>&1; then
    if $SUDO_PREFIX docker info >/dev/null 2>&1; then
      info "Docker 已成功啟動。"
      return
    fi
  fi

  error "無法啟動 Docker，請手動檢查 Docker 服務狀態後再試。"
}

ensure_docker_running

info "Using target directory: $TARGET_DIR"
mkdir -p "$TARGET_DIR"
cd "$TARGET_DIR"

info "Downloading PentAGI installer from $DOWNLOAD_URL"
wget -O installer.zip "$DOWNLOAD_URL"

info "Extracting installer"
unzip -o installer.zip >/dev/null
chmod +x installer

info "Cleaning up installer archive"
rm -f installer.zip

info "Starting PentAGI interactive installer"
$SUDO_PREFIX ./installer
