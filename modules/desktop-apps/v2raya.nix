{
  config,
  lib,
  pkgsUnstable,
  ...
}:
{
  options = {
    v2raya.enable = lib.mkEnableOption "enable v2raya";
  };

  config = lib.mkIf config.v2raya.enable {
    services.v2raya = {
      enable = true;
      package = pkgsUnstable.v2raya;
    };
  };
}
