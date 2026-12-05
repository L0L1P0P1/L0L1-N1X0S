{
  config,
  lib,
  pkgsUnstable,
  ...
}:
{
  options = {
    v2rayn.enable = lib.mkEnableOption "enable v2rayN";
  };

  config = lib.mkIf config.v2rayn.enable {
    environment.systemPackages = with pkgsUnstable; [
      # Avalonia falls back to slow software rendering without libGL on the loader path
      (symlinkJoin {
        name = "v2rayn-gl";
        paths = [ v2rayn ];
        nativeBuildInputs = [ makeWrapper ];
        postBuild = ''
          wrapProgram $out/bin/v2rayN \
            --prefix LD_LIBRARY_PATH : ${lib.makeLibraryPath [ libGL ]}
        '';
        inherit (v2rayn) meta;
      })
    ];
  };
}
