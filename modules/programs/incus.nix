{
  config,
  lib,
  pkgs,
  ...
}:
{
  options.incus = {
    enable = lib.mkEnableOption "enables incus";
  };

  config = lib.mkIf config.incus.enable {

    virtualisation.incus = {
      enable = true;
      ui.enable = true;
    };
    networking.nftables.enable = true;

  };
}
