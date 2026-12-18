#!/bin/bash
# Stopper mock-serveren.
set -euo pipefail
DIR="$(cd "$(dirname "$0")" && pwd)"
PIDFILE="$DIR/mock-server.pid"
if [ -f "$PIDFILE" ]; then
  if kill "$(cat "$PIDFILE")" 2>/dev/null; then
    rm -f "$PIDFILE"
    echo "Mock-server stoppet"
  else
    rm -f "$PIDFILE"
    echo "Serveren kjørte ikke – fjernet utdatert pid-fil"
  fi
else
  echo "Ingen server å stoppe"
fi
