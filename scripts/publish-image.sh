#!/usr/bin/env bash
set -euo pipefail
source_ref=rikkei-ss08-bai03-service:1.0.0
target_ref=ghcr.io/ng-trng-phcc/payment-service:1.0.0
docker tag "$source_ref" "$target_ref"
source_id="$(docker image inspect "$source_ref" --format '{{.Id}}')"
target_id="$(docker image inspect "$target_ref" --format '{{.Id}}')"
test "$source_id" = "$target_id"
printf 'Both tags reference %s\n' "$source_id"
docker push "$target_ref"
