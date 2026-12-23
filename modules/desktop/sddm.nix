{
  config,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.synthesis.desktop.sddm;
  sddm-astronaut = (
    pkgs.sddm-astronaut.override {
      embeddedTheme = "jake_the_dog";
    }
  );
in
{
  options.synthesis.desktop.sddm.enable =
    lib.mkEnableOption "SDDM display manager with Astronaut theme";

  config = lib.mkIf cfg.enable {
    environment.systemPackages = [ sddm-astronaut ];

    # Display manager
    services.displayManager.sddm = {
      enable = true;
      wayland.enable = true;
      extraPackages = with pkgs; [
        kdePackages.qtmultimedia # Required for video backgrounds/audio
      ];
      theme = "sddm-astronaut-theme";
    };
  };
}
