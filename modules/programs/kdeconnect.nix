{
  config,
  pkgs,
  lib,
  ...
}:
{
  options.kdeconnect.enable = lib.mkEnableOption "enables kdeconnect (with valent)";

  config = lib.mkIf config.kdeconnect.enable {
    programs.kdeconnect = {
      enable = true;
      package = pkgs.valent;
      openFirewall = config.programs.kdeconnect.enable;
    };
  };
}
