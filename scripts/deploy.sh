#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
case "${1:-}" in
  dev) port=8081 ;;
  test) port=8082 ;;
  prod) port=8083 ;;
  *) echo 'Usage: bash scripts/deploy.sh dev|test|prod v1.0.0'; exit 1 ;;
esac
tag=${2:-}
[[ "$tag" =~ ^v[0-9]+\.[0-9]+\.[0-9]+$ ]] || exit 1

export APP_PORT=$port APP_IMAGE="timescale-api:$tag" COMPOSE_PROJECT_NAME="timescale-$1"
umask 077
mkdir -p "$HOME/.config/timescale-ci"
secret="$HOME/.config/timescale-ci/$1"
if [[ ! -f "$secret" ]]; then
  openssl rand -hex 24 > "$secret"
fi
export DB_PASSWORD=$(<"$secret")
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
base="https://github.com/Vladimir-Koryukov/timescale-ci/releases/download/$tag"
for asset in api.tar.gz SHA256SUMS; do
  curl -fsSL --retry 3 "$base/$asset" -o "$tmp/$asset"
done
(cd "$tmp" && sha256sum -c SHA256SUMS)
docker load -i "$tmp/api.tar.gz"
docker compose up -d --no-build --wait --wait-timeout 90
docker compose ps
curl -fsS --retry 10 --retry-all-errors --retry-delay 2 "http://127.0.0.1:$port/api/results"
echo
echo "$1: $APP_IMAGE"
