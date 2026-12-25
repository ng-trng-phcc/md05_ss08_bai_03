#!/usr/bin/env bash
set -euo pipefail
image='ghcr.io/ng-trng-phcc/payment-service:1.0.0'
docker buildx imagetools inspect "$image"
docker pull "$image"
