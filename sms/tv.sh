#!/usr/bin/env bash
# Shows an Android TV in a window on the mini, with the flags the audit sets for a TV
# (~/.files/atlas/projects/building/scrcpy/audit.md, "Flags for the TV"):
#   --no-audio               on Android 11 the default capture mutes the TV and opens a shell activity on it
#   --no-clipboard-autosync  the mini's clipboard (the PC's too, through Deskflow) stays off the TV
#   --no-power-on            no POWER press at start, which would switch the TV on
# Usage: sms/tv.sh <ip:port> [scrcpy flags...]   e.g. --no-control for view only
set -euo pipefail
cd "$(dirname "$0")/.."

if [ $# -lt 1 ]; then
  echo "usage: $0 <ip:port> [scrcpy flags...]" >&2
  exit 1
fi
serial="$1"
shift

# An adb server started from here skips mDNS: its bridge aborts mid-walk and drops keys (sms-tv tv-pb2).
export ADB_MDNS=0
adb start-server
adb connect "$serial"   # a fresh adb server doesn't know a TCP device yet
exec ./run build-sms -s "$serial" --no-audio --no-clipboard-autosync --no-power-on "$@"
