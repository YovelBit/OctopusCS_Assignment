#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"

install_docker() {
  if [ "$(uname -s)" != "Linux" ]; then
    echo "Docker is not installed. Please install Docker Desktop and rerun."
    exit 1
  fi
  echo "Docker not found, installing it..."
  SUDO=""
  [ "$(id -u)" -ne 0 ] && SUDO="sudo"
  curl -fsSL https://get.docker.com | $SUDO sh
  $SUDO systemctl enable --now docker 2>/dev/null || true
}

command -v docker >/dev/null || install_docker

DOCKER="docker"
docker info >/dev/null 2>&1 || DOCKER="sudo docker"

$DOCKER compose version >/dev/null || { echo "Docker Compose plugin is required"; exit 1; }

echo "Provisioning from scratch..."
$DOCKER compose down -v
$DOCKER compose up -d --build

echo "Waiting for the app..."
for i in $(seq 1 30); do
  page=$(curl -fs http://localhost:3000 || true)
  if echo "$page" | grep -q "5 apples"; then
    echo "OK, the page returned:"
    echo "$page"
    if command -v xdg-open >/dev/null; then xdg-open http://localhost:3000 >/dev/null 2>&1 || true
    elif command -v open >/dev/null; then open http://localhost:3000 || true
    elif command -v cmd.exe >/dev/null; then cmd.exe //c start "" http://localhost:3000 || true
    fi
    exit 0
  fi
  sleep 2
done

echo "App did not respond in time"
$DOCKER compose logs
exit 1