#!/usr/bin/env sh
set -eu

NAME="controlled-failure"

docker rm -f "$NAME" >/dev/null 2>&1 || true

echo "Starting controlled failure scenario..."
docker run --name "$NAME" alpine:3.20 sh -c '
  echo "startup: process initialized"
  echo "startup: configuration validation failed" >&2
  exit 78
' >/dev/null 2>&1 || true

echo
echo "=== CONTAINER STATE ==="
docker inspect "$NAME" --format \
'status={{.State.Status}}
exit_code={{.State.ExitCode}}
error={{.State.Error}}
started={{.State.StartedAt}}
finished={{.State.FinishedAt}}'

echo
echo "=== APPLICATION OUTPUT ==="
docker logs "$NAME" 2>&1 || true

echo
echo "=== PROCESS INSPECTION ==="
docker top "$NAME" || true

echo
echo "=== FINAL CLEANUP ==="
docker rm "$NAME" >/dev/null
echo "Failure analysis completed."
