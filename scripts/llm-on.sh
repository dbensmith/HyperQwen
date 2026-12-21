#!/bin/bash
# Start the Qwen4 server with the settings in qwen4/.env (MODE and the rest).
set -euo pipefail
export PATH=/usr/bin:/bin
export HOME=/home/pengwin
exec /usr/bin/docker compose -f /home/pengwin/repos/HyperQwen/qwen4/docker-compose.yml up -d
