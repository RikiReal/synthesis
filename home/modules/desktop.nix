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

  # Command line JSON processor
  programs.jq = {
    enable = true;
  };
}
