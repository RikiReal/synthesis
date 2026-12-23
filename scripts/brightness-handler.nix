{
  writeShellApplication,
  ddcutil,
  brightnessctl,
  util-linux,
  gawk,
  procps,
  coreutils,
  bash,
}:

writeShellApplication {
  name = "brightness-handler";
  runtimeInputs = [
    ddcutil
    brightnessctl
    util-linux
    gawk
    procps
    coreutils
    bash
  ];
  text = ''
    # Configuration
    STATE_FILE="$XDG_RUNTIME_DIR/brightness_target"
    LOCK_FILE="$XDG_RUNTIME_DIR/brightness_target.lock"
    WOB_SOCK="$XDG_RUNTIME_DIR/wob.sock"
    STEP=5
    TIMEOUT=0.2 # 200ms
    action="''${1:-}"

    # 1. Open file descriptor 9 and acquire an exclusive lock.
    # Rapid hotkey presses will wait here in a queue (usually for just a few milliseconds)
    # ensuring they process the updated state file sequentially.
    exec 9>"$LOCK_FILE"
    flock 9

    if [ ! -f "$STATE_FILE" ]; then
      current=$(ddcutil getvcp 10 --terse | awk -F " " '{print $4}')
      echo "$current" >"$STATE_FILE"
    fi
    val=$(cat "$STATE_FILE")

    if [ "$action" = "inc" ]; then
      val=$((val + STEP))
    else
      val=$((val - STEP))
    fi

    if [ "$val" -gt 100 ]; then
      val=100
    fi
    if [ "$val" -lt 0 ]; then
      val=0
    fi

    echo "$val" >"$STATE_FILE"
    echo "$val" >"$WOB_SOCK"

    # 2. Safely kill the previous debounce timer now that we hold the lock
    pkill -f "ddcutil-executor" || true

    # 3. Spawn the new setter in the background
    (
      # CRITICAL: Close the lock file descriptor (9) in this subshell.
      # If you do not do this, the lock will remain held while `sleep` runs,
      # defeating the purpose of the debounce and causing severe input lag.
      exec 9>&-
      exec -a ddcutil-executor bash -c 'sleep "$1" && ddcutil setvcp 10 "$2"' _ "$TIMEOUT" "$val"
    ) &
  '';
}
