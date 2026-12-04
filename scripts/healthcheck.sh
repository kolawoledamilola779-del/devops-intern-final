#!/bin/sh

set -eu

URL="${1:-http://localhost:8080}"

echo "Checking application health at: $URL"

if ! command -v curl >/dev/null 2>&1; then
    echo "ERROR: curl is not installed." >&2
    exit 1
fi

HTTP_STATUS=$(curl -sS -o /dev/null -w "%{http_code}" "$URL") || {
    echo "ERROR: Unable to connect to $URL" >&2
    exit 1
}

if [ "$HTTP_STATUS" = "200" ]; then
    echo "SUCCESS: Application is healthy. HTTP status: $HTTP_STATUS"
    exit 0
else
    echo "ERROR: Application is unhealthy. HTTP status: $HTTP_STATUS" >&2
    exit 1
fi

