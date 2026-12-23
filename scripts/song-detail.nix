{
  writeShellApplication,
  playerctl,
}:

writeShellApplication {
  name = "song-detail";
  runtimeInputs = [
    playerctl
  ];
  text = ''
    # https://www.hyprflux.dev/features/hyprlock#song-detail-script
    # Get current playing song from playerctl
    if playerctl status &>/dev/null; then
      artist=$(playerctl metadata artist 2>/dev/null || true)
      title=$(playerctl metadata title 2>/dev/null || true)

      if [[ -n "$artist" && -n "$title" ]]; then
        echo "♪ $artist - $title ♪"
      elif [[ -n "$title" ]]; then
        echo "♪ $title ♪"
      else
        echo "♪ Music Playing ♪"
      fi
    else
      echo ""
    fi
  '';
}
