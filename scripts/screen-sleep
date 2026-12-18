#!/bin/sh
set -eu

# DISPLAY falls back to :0 so this also works from a TTY or ssh session.
export DISPLAY="${DISPLAY:-:0}"

case "${1:-}" in
  short) timeout=600 ;;
  long) timeout=7200 ;;
  "")
    # Captured rather than piped so an xset failure sets the exit status.
    state=$(xset q)
    echo "$state" | awk '
      /Standby:/ { seconds = $2 }
      /DPMS is Enabled/ { enabled = 1 }
      END { print (enabled && seconds) ? seconds / 60 " minutes" : "disabled" }
    '
    exit
    ;;
  *)
    echo "usage: ${0##*/} [short|long]" >&2
    exit 2
    ;;
esac

# dpms args: standby, suspend, off timeouts in seconds.
exec xset dpms "$timeout" "$timeout" "$timeout"
