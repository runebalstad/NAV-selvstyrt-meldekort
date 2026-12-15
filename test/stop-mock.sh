#!/bin/bash
# Stopper mock-serveren.
set -euo pipefail
DIR="$(cd "$(dirname "$0")" && pwd)"
PIDFILE="$DIR/mock-server.pid"
[ -f "$PIDFILE" ] && kill "$(cat "$PIDFILE")" 2>/dev/null && rm -f "$PIDFILE" && echo "Mock-server stoppet" || echo "Ingen server å stoppe"
