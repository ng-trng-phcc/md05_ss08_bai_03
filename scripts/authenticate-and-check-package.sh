#!/usr/bin/env bash
set -euo pipefail
set +x

: "${DOCKER_HOST:?Set DOCKER_HOST to the assignment-only Docker socket first}"
auth_dir="/tmp/opencode/md05_ss08_bai_03/docker-auth"
install -d -m 700 "$auth_dir"
export DOCKER_CONFIG="$auth_dir"
umask 077

read -r -s -p 'Enter GHCR PAT (classic; write:packages only): ' CR_PAT
printf '\n'
export GH_TOKEN="$CR_PAT"
if ! printf '%s' "$CR_PAT" | docker login ghcr.io --username ng-trng-phcc --password-stdin; then
  unset CR_PAT GH_TOKEN
  exit 1
fi
unset CR_PAT

echo 'Checking all visible container package names for payment-service...'
packages="$(gh api --paginate '/user/packages?package_type=container&per_page=100' \
  --jq '.[] | select(.name == "payment-service") | {name, id, visibility, html_url, repository: .repository.full_name}')"
if [[ -z "$packages" ]]; then
  echo 'No payment-service package is listed to this authenticated account.'
else
  printf '%s\n' "$packages"
  echo 'Existing package found; inspect provenance and versions before any tag/push.'
  gh api --paginate '/user/packages/container/payment-service/versions?per_page=100' \
    --jq '.[] | {id, name, created_at, updated_at, html_url}'
  if gh api --paginate '/user/packages/container/payment-service/versions?per_page=100' \
      --jq -e 'any(.[]; .name == "1.0.0")' >/dev/null; then
    echo 'STOP: version 1.0.0 already exists. Do not overwrite.' >&2
    unset GH_TOKEN
    exit 3
  fi
  echo 'Package exists but no 1.0.0 version was listed; verify provenance and authorization before continuing.' >&2
  unset GH_TOKEN
  exit 2
fi
unset GH_TOKEN
echo 'Collision check returned no existing payment-service package. Preserve isolated Docker config until logout/cleanup.'
