#!/bin/bash
# Stop the Qwen4 server. `down` removes the container, so it stays off across reboots.
set -euo pipefail
export PATH=/usr/bin:/bin
export HOME=/home/pengwin
exec /usr/bin/docker compose -f /home/pengwin/repos/HyperQwen/qwen4/docker-compose.yml down
