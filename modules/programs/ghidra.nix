{
  config,
  lib,
  pkgs,
  ...
}:
{
  options.ghidra.enable = lib.mkEnableOption "enables ghidra";

  config = lib.mkIf config.ghidra.enable {
    environment.systemPackages = [ pkgs.ghidra ];
  };
}
