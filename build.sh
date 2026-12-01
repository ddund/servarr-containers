#!/bin/bash
set -euo pipefail

# Build an app image from its apps/<app>.env definition.
#
# Usage: ./build.sh <app> [image-name]   (default image name: <app>)

app="${1:?usage: $0 <app> [image-name]}"
image="${2:-$app}"

cd "$(git rev-parse --show-toplevel)"
# shellcheck source=/dev/null
source "apps/$app.env"

buildah bud \
    --file "${CONTAINERFILE:-Containerfile}" \
    --build-arg APP_NAME="$APP_NAME" \
    --build-arg VERSION="$VERSION" \
    --build-arg BRANCH="${BRANCH:-}" \
    --build-arg PORT="$PORT" \
    --build-arg URL="https://github.com/$UPSTREAM/releases/download/v$VERSION/$ASSET" \
    --build-arg SHA256="$SHA256" \
    --build-arg REVISION="$(git rev-parse --short HEAD 2>/dev/null || echo unknown)" \
    --tag "$image:latest" \
    --tag "$image:$VERSION" \
    .
