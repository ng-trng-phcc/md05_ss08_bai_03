#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"
docker build --tag rikkei-ss08-bai03-service:1.0.0 .
docker image inspect rikkei-ss08-bai03-service:1.0.0 \
  --format 'ID={{.Id}} OS={{.Os}} ARCH={{.Architecture}} SIZE={{.Size}} ENTRYPOINT={{json .Config.Entrypoint}} LABELS={{json .Config.Labels}}'
