#!/usr/bin/env sh
set -eu

NAME="${1:-container-automation}"

echo "=== STATE ==="
docker inspect "$NAME" --format \
'status={{.State.Status}}
health={{if .State.Health}}{{.State.Health.Status}}{{else}}not-configured{{end}}
exit={{.State.ExitCode}}
restarts={{.RestartCount}}
image={{.Config.Image}}'

echo
echo "=== PROCESSES ==="
docker top "$NAME" || true

echo
echo "=== LOGS ==="
docker logs --tail 50 "$NAME" || true

echo
echo "=== NETWORK ==="
docker inspect "$NAME" --format '{{json .NetworkSettings.Networks}}' || true

echo
echo "=== MOUNTS ==="
docker inspect "$NAME" --format '{{json .Mounts}}' || true

echo
echo "=== RESOURCES ==="
docker stats --no-stream "$NAME" || true
