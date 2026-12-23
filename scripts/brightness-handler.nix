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
    action="''${1:-}"
    case "$action" in
      inc | dec) ;;
      *)
        printf 'Usage: %s {inc|dec}\n' "$0" >&2
        exit 1
        ;;
    esac

    # Configuration
    STATE_FILE="$XDG_RUNTIME_DIR/brightness_target"
    LOCK_FILE="$XDG_RUNTIME_DIR/brightness_target.lock"
    WOB_SOCK="$XDG_RUNTIME_DIR/wob.sock"
    STEP=5
    TIMEOUT=0.2 # 200ms

    is_uint() {
      [[ "$1" =~ ^[0-9]+$ ]]
    }

    has_backlight() {
      brightnessctl --class=backlight --machine-readable info >/dev/null 2>&1
    }

    read_initial_brightness() {
      local initial=""

      if has_backlight; then
        initial=$(
          brightnessctl --class=backlight --machine-readable info 2>/dev/null \
            | awk -F',' '{gsub(/%/, "", $4); print $4}' || true
        )
        if is_uint "$initial"; then
          printf '%s\n' "$initial"
          return
        fi
      fi

      initial=$(ddcutil getvcp 10 --terse 2>/dev/null | awk '{print $4}' || true)
      if is_uint "$initial"; then
        printf '%s\n' "$initial"
        return
      fi

      printf '50\n'
    }

    # 1. Open file descriptor 9 and acquire an exclusive lock.
    # Rapid hotkey presses will wait here in a queue (usually for just a few milliseconds)
    # ensuring they process the updated state file sequentially.
    exec 9>"$LOCK_FILE"
    flock 9

    val=""
    if [ -f "$STATE_FILE" ]; then
      val=$(cat "$STATE_FILE" 2>/dev/null || true)
    fi
    if ! is_uint "$val"; then
      val=$(read_initial_brightness)
    fi

    if [ "$action" = "inc" ]; then
      val=$((10#$val + STEP))
    else
      val=$((10#$val - STEP))
    fi

    if [ "$val" -gt 100 ]; then
      val=100
    elif [ "$val" -lt 0 ]; then
      val=0
    fi

    printf '%s\n' "$val" >"$STATE_FILE"
    if [ -p "$WOB_SOCK" ]; then
      printf '%s\n' "$val" >"$WOB_SOCK" || true
    fi

    # 2. Apply immediately to internal laptop backlight (zero latency)
    if has_backlight; then
      brightnessctl --class=backlight set "''${val}%" >/dev/null 2>&1 || true
    fi

    # 3. Safely kill the previous debounce timer now that we hold the lock
    pkill -f "ddcutil-executor" || true

    # 4. Spawn the debounced external DDC/CI setter for all connected monitors
    (
      # CRITICAL: Close the lock file descriptor (9) in this subshell.
      # If you do not do this, the lock will remain held while `sleep` runs,
      # defeating the purpose of the debounce and causing severe input lag.
      exec 9>&-
      exec -a ddcutil-executor bash -c '
        sleep "$1"
        target="$2"
        while IFS= read -r display; do
          [ -n "$display" ] || continue
          ddcutil --display "$display" setvcp 10 "$target" >/dev/null 2>&1 || true
        done < <((ddcutil detect --terse 2>/dev/null || true) | awk "/^Display / {print \$2}")
      ' _ "$TIMEOUT" "$val"
    ) </dev/null >/dev/null 2>&1 &
  '';
}
