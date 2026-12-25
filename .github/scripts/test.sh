#!/usr/bin/env bash
set -euo pipefail

GOOSE="${GOOSE:-goose}"

"$GOOSE" check goosegram.goose
"$GOOSE" check test/mock_server.goose
for file in examples/*.goose test/*_test.goose; do
    "$GOOSE" check "$file"
done

for file in test/*_test.goose; do
    case "$file" in
        *http_mock_test.goose|*keepalive_test.goose) ;;
        *) "$GOOSE" "$file" ;;
    esac
done

"$GOOSE" test/mock_server.goose -- 18080 &
mock_pid=$!
trap 'kill "$mock_pid" 2>/dev/null || true' EXIT
for _ in $(seq 1 50); do
    if (exec 3<>/dev/tcp/127.0.0.1/18080) 2>/dev/null; then
        break
    fi
    sleep 0.2
done

MOCK_PORT=18080 "$GOOSE" test/http_mock_test.goose
MOCK_PORT=18080 "$GOOSE" test/keepalive_test.goose

echo "All GooseGram tests passed."
