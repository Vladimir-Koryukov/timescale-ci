#!/usr/bin/env bash
set -euo pipefail

url="http://127.0.0.1:${APP_PORT:-8080}"
for attempt in {1..30}; do
  if curl -fsS "$url/api/results" >/dev/null 2>&1; then
    break
  fi
  sleep 1
done

sample=$(mktemp)
trap 'rm -f "$sample"' EXIT
printf '2025-01-01;1.5;10\n2025-01-02;2.5;20\n' > "$sample"
curl -fsS -F "file=@$sample;filename=ci.csv" "$url/api/files/upload" | jq -e '.rowsInserted == 2'
curl -fsS "$url/api/results?fileName=ci.csv" | jq -e '.items[0] | .medianValue == 15 and .avgValue == 15'
curl -fsS "$url/api/files/ci.csv/values/latest" | jq -e 'map(.value) == [20,10]'
