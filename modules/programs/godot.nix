{
  config,
  lib,
  pkgs,
  ...
}:
{
  options.godot = {
    enable = lib.mkEnableOption "enables godot";
  };

  config = lib.mkIf config.godot.enable {
    environment.systemPackages = [
      pkgs.godot
    ];
  };
}
