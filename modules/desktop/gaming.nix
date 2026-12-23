{
  config,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.synthesis.desktop.gaming;
  enabledAccounts = lib.filterAttrs (_: u: u.enable) config.synthesis.core.users.accounts;
  hmAccounts = lib.filterAttrs (_: u: u.homeManager.enable) enabledAccounts;
in
{
  options.synthesis.desktop.gaming.enable =
    lib.mkEnableOption "Gaming support (Steam, GameMode, and MangoHud)";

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

    users.users = lib.mkIf config.synthesis.core.users.enable (
      lib.mapAttrs (_: _: {
        extraGroups = [ "gamemode" ];
      }) enabledAccounts
    );

    home-manager.users = lib.mkIf config.synthesis.core.users.enable (
      lib.mapAttrs (_: _: {
        home.packages = [ pkgs.mangohud ];
      }) hmAccounts
    );
  };
}
