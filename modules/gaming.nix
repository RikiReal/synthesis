{
  config,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.synthesis.desktop.gaming;
in
{
  options.synthesis.desktop.gaming.enable = lib.mkEnableOption "Gaming support (Steam and GameMode)";

  config = lib.mkIf cfg.enable {
    programs.gamemode.enable = true;
    programs.steam = {
      enable = true;
      protontricks.enable = true;
      # remotePlay.openFirewall = true;
      extraCompatPackages = with pkgs; [
        proton-ge-bin
      ];
    };
  };
}
