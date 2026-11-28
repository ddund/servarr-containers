#!/bin/sh
set -eu

exec "/opt/app/bin/${APP_NAME}" "$@"
