{
  writeShellApplication,
  playerctl,
  gnused,
}:

writeShellApplication {
  name = "album-art";
  runtimeInputs = [
    playerctl
    gnused
  ];
  text = ''
    # Fetch the current album art from playerctl and return a clean local path
    artUrl=$(playerctl metadata mpris:artUrl 2>/dev/null || true)

    # Strip 'file://' using sed and output the clean path
    printf '%s\n' "$artUrl" | sed 's|^file://||'
  '';
}
