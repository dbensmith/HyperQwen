#!/bin/bash
# llm-status.sh — is the Qwen4 server (qwen4/docker-compose.yml) serving?
#
# Checks that the compose service qwen4 is running, then probes /health on the
# configured port: $PORT (if set) > qwen4/.env's PORT line > upstream's 8000
# default. Only the PORT line is read, so no other .env value enters this
# process's environment or output.
#
# Usage: llm-status.sh [-v]
#   -v  one detail line on stderr (mode, container state, endpoint)
#
# stdout: "on" or "off" — the monitor contract; detail never touches it.
# Exit:   0 = on, 1 = off (not running, or /health failing), 2 = usage error.
#
# WSL bare-environment pin (same as llm-on.sh / llm-off.sh):
set -uo pipefail
export PATH=/usr/bin:/bin
export HOME=/home/pengwin
REPO=/home/pengwin/repos/HyperQwen
COMPOSE=(docker compose -f "$REPO/qwen4/docker-compose.yml")
ENV_FILE="$REPO/qwen4/.env"

verbose=0
while [ $# -gt 0 ]; do
  case "$1" in
    -v|--verbose) verbose=1 ;;
    *)
      echo "usage: llm-status.sh [-v]" >&2
      exit 2
      ;;
  esac
  shift
done

# Port: environment > qwen4/.env's PORT line > the 8000 default. The value is
# trimmed of whitespace and any surrounding quotes (CRLF hosts, quoted values).
port=${PORT:-}
if [ -z "$port" ] && [ -f "$ENV_FILE" ]; then
  port=$(grep -E '^[[:space:]]*PORT=' "$ENV_FILE" 2>/dev/null | tail -n 1 | cut -d= -f2)
  port=${port//[$' \t\r"\'']/}
fi
port=${port:-8000}

cid=$("${COMPOSE[@]}" ps -q qwen4 2>/dev/null | head -n 1)
state=none; mode=
if [ -n "$cid" ]; then
  state=$(docker inspect -f '{{.State.Status}}' "$cid" 2>/dev/null)
  mode=$(docker inspect -f '{{range .Config.Env}}{{println .}}{{end}}' "$cid" 2>/dev/null | sed -n 's/^MODE=//p' | tail -n 1)
fi
detail="llm-status: mode=${mode:-conc} state=${state:-none} endpoint=http://127.0.0.1:${port}"

if [ "$state" = "running" ] && /usr/bin/curl -sf -m 5 -o /dev/null "http://127.0.0.1:${port}/health"; then
  echo on
  [ "$verbose" = 1 ] && echo "$detail" >&2
  exit 0
fi
[ "$verbose" = 1 ] && echo "$detail /health failed" >&2
echo off
exit 1
