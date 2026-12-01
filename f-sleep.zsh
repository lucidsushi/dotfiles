# MAC Sleep control: allnighter / awake / zzz
# Tracks its own caffeinate by PID, so caffeinates started by other apps
# (Claude Code runs one) are never mistaken for ours or killed.

_ALLNIGHTER_PIDFILE="${TMPDIR:-/tmp}/allnighter.pid"

# True if our caffeinate is still alive (and the PID wasn't reused by something else)
_allnighter_running() {
  local pid
  [[ -r $_ALLNIGHTER_PIDFILE ]] || return 1
  pid=$(<$_ALLNIGHTER_PIDFILE)
  [[ ${$(ps -o comm= -p $pid 2>/dev/null):t} == caffeinate ]]
}

# Keep the Mac running all night, screen off
allnighter() {
  if ! _allnighter_running; then
    caffeinate -i >/dev/null 2>&1 &!
    echo $! >| $_ALLNIGHTER_PIDFILE
  fi
  pmset displaysleepnow
}

# Back to normal sleep behaviour
awake() {
  _allnighter_running && kill "$(<$_ALLNIGHTER_PIDFILE)"
  rm -f $_ALLNIGHTER_PIDFILE
}

# Put the whole Mac to sleep right now
zzz() {
  awake
  pmset sleepnow
}
