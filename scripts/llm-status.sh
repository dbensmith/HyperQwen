#!/bin/bash
# llm-status.sh — is the LLM serving, and on which profile?
#
# Discovers the running compose profile (docker compose ps, the Makefile's
# single|batch idiom), then probes that profile's /health on the configured
# port: $PORT (if set) > the .env's PORT line > the 18020 default. Only the
# .env's PORT line is read, so no other .env value enters this process's
# environment or output.
#
# Usage: llm-status.sh [single|batch] [-v]
#   no args       auto-detect the running single|batch profile
#   single|batch  probe that specific profile instead
#   -v            one detail line on stderr (profile, container state, endpoint)
#
# stdout: "on" or "off" — the monitor contract; detail never touches it.
# Exit:   0 = on, 1 = off (nothing running, or /health failing), 2 = usage error.
#
# WSL bare-environment pin (same as llm-on.sh / llm-off.sh):
set -uo pipefail
export PATH=/usr/bin:/bin
export HOME=/home/pengwin
REPO=/home/pengwin/repos/HyperQwen

profile=
verbose=0
while [ $# -gt 0 ]; do
  case "$1" in
    -v|--verbose) verbose=1 ;;
    single|batch) profile=$1 ;;
    -h|--help|*)
      echo "usage: llm-status.sh [single|batch] [-v]" >&2
      exit 2
      ;;
  esac
  shift
done

cd "$REPO" || exit 2

# Which profile is actually running, per compose (the Makefile's single|batch idiom).
running=$(docker compose ps --status running --services 2>/dev/null | grep -xE 'single|batch' | head -n 1)
[ -z "$profile" ] && profile=$running

# Port: environment > the .env's PORT line > the 18020 default. The value is
# trimmed of whitespace and any surrounding quotes (CRLF hosts, quoted values).
port=${PORT:-}
if [ -z "$port" ] && [ -f "$REPO/.env" ]; then
  port=$(grep -E '^[[:space:]]*PORT=' "$REPO/.env" 2>/dev/null | tail -n 1 | cut -d= -f2)
  port=${port//[$' \t\r"\'']/}
fi
port=${port:-18020}

if [ -n "$profile" ]; then
  # compose v5.x: `ps` takes the service as a positional argument (no --service flag).
  state=$(docker compose ps "$profile" --format '{{.State}}' 2>/dev/null | head -n 1)
  if [ "$state" = "running" ] && /usr/bin/curl -sf -m 5 -o /dev/null "http://127.0.0.1:${port}/health"; then
    echo on
    [ "$verbose" = 1 ] && echo "llm-status: profile=$profile state=$state endpoint=http://127.0.0.1:${port}" >&2
    exit 0
  fi
  [ "$verbose" = 1 ] && echo "llm-status: profile=$profile state=${state:-none} endpoint=http://127.0.0.1:${port} /health failed" >&2
  echo off
  exit 1
fi

[ "$verbose" = 1 ] && echo "llm-status: no single|batch profile running (port would be ${port})" >&2
echo off
exit 1
