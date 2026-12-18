#!/bin/bash
# Starter lokal mock-server for NAV-meldekort-test (port 8765).
set -euo pipefail
DIR="$(cd "$(dirname "$0")" && pwd)"
PIDFILE="$DIR/mock-server.pid"

if [ -f "$PIDFILE" ] && kill -0 "$(cat "$PIDFILE")" 2>/dev/null; then
  echo "Mock-server kjører allerede (pid $(cat "$PIDFILE"))"
  exit 0
fi
# Bind eksplisitt til loopback – standarden lytter på alle grensesnitt (LAN).
nohup python3 -m http.server 8765 --bind 127.0.0.1 --directory "$DIR" >/tmp/nav-mock.log 2>&1 &
echo $! >"$PIDFILE"
sleep 1
echo "Mock-server startet på http://127.0.0.1:8765 (pid $(cat "$PIDFILE"))"
