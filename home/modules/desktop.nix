{ config, ... }:

{

  # Web browser
  programs.firefox = {
    enable = true;
    profiles = {
      default = {
        id = 0;
        name = "Default";
      };
    };
    configPath = "${config.xdg.configHome}/mozilla/firefox";
  };

  # Visual code editor
  programs.zed-editor = {
    enable = true;
    userSettings = {
      theme = "Rosé Pine Moon";
    };
    extensions = [ "Rosé Pine" ];
  };

  # Notification center
  services.swaync = {
    enable = true;
    settings = {
      positionX = "left";
      hide-on-clear = true;
      widgets = [
        "title"
        "dnd"
        "mpris"
        "notifications"
      ];
      widget-config = {
        mpris = {
          autohide = true;
          show-album-art = "when-available";
          loop-carousel = false;
        };
      };
    };
  };

  # Media Player control
  services.playerctld = {
    enable = true;
  };

  # Command line JSON processor
  programs.jq = {
    enable = true;
  };

  # Automount removable media
  services.udiskie = {
    enable = true;
  };

  # Wayland overlay bar (for audio, brightness, etc.)
  services.wob = {
    enable = true;
    settings = {
      "" = {
        timeout = 1000;
        max = 100;
        anchor = "bottom center";
        margin = 200;
      };
    };
  };

}
