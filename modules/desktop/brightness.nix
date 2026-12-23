{
  config,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.synthesis.desktop.brightness;
  enabledAccounts = lib.filterAttrs (_: u: u.enable) config.synthesis.core.users.accounts;
  hmAccounts = lib.filterAttrs (_: u: u.homeManager.enable) enabledAccounts;
in
{
  options.synthesis.desktop.brightness.enable = lib.mkOption {
    type = lib.types.bool;
    default = config.synthesis.desktop.wayland.enable;
    defaultText = lib.literalExpression "config.synthesis.desktop.wayland.enable";
    description = "Display brightness control (I2C/DDC external monitors via ddcutil and internal backlights via brightnessctl).";
  };

  config = lib.mkIf cfg.enable {
    hardware.i2c.enable = true;

    users.users = lib.mkIf config.synthesis.core.users.enable (
      lib.mapAttrs (_: _: {
        extraGroups = [ "i2c" ];
      }) enabledAccounts
    );

    home-manager.users = lib.mkIf config.synthesis.core.users.enable (
      lib.mapAttrs (_: _: {
        home.packages = with pkgs; [
          ddcutil # External monitor brightness control (DDC/CI)
          brightnessctl # Internal backlight brightness control
          synthesis.brightness-handler
        ];
      }) hmAccounts
    );
  };
}
