#!/bin/bash
set -euo pipefail

# Start an image and check it answers, reports pinned version and that it has self-update disabled.
#
# Usage: ./smoke-test.sh <app> <image>

app="${1:?usage: $0 <app> <image>}"
image="${2:?usage: $0 <app> <image>}"

cd "$(git rev-parse --show-toplevel)"
# shellcheck source=/dev/null
source "apps/$app.env"

cid="$(podman run --detach --publish "127.0.0.1::$PORT" "$image")"
trap 'podman logs "$cid" | tail --lines 30; podman rm --force "$cid" > /dev/null' EXIT
url="http://127.0.0.1:$(podman port "$cid" "$PORT/tcp" | head --lines 1 | sed 's/.*://')"

for _ in $(seq 1 60); do
    curl --fail --silent "$url/ping" > /dev/null && break
    sleep 2
done
curl --fail --silent "$url/ping" > /dev/null || { echo "$app did not answer on /ping"; exit 1; }

key="$(podman exec "$cid" sed --quiet 's:.*<ApiKey>\(.*\)</ApiKey>.*:\1:p' /config/config.xml)"
status="$(curl --fail --silent --header "X-Api-Key: $key" "$url/api/$API/system/status" | tr --delete ' \n')"
echo "$status" | grep --quiet "\"version\":\"$VERSION\"" || { echo "unexpected version: $status"; exit 1; }
echo "$status" | grep --quiet --ignore-case '"packageUpdateMechanism":"docker"' || { echo "self-update not disabled: $status"; exit 1; }

echo "$app $VERSION OK"
