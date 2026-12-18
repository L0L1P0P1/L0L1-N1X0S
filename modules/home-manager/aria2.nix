{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfgDir = "${config.xdg.configHome}/aria2";
  stateDir = "${config.xdg.stateHome}/aria2";
  secretFile = "${cfgDir}/secret";
  sessionFile = "${stateDir}/session";

  # The RPC secret is generated on first start and kept out of the repo.
  # Paste its contents into the browser extension.
  prestart = pkgs.writeShellScript "aria2-prestart" ''
    mkdir -p ${stateDir}
    touch ${sessionFile}
    if [ ! -s ${secretFile} ]; then
      umask 077
      ${pkgs.openssl}/bin/openssl rand -hex 16 > ${secretFile}
    fi
  '';

  start = pkgs.writeShellScript "aria2-start" ''
    exec ${pkgs.aria2}/bin/aria2c \
      --conf-path=${cfgDir}/aria2.conf \
      --rpc-secret="$(cat ${secretFile})"
  '';
in
{
  options = {
    aria2.enable = lib.mkEnableOption "enables aria2 daemon with RPC for browser integration";
  };

  config = lib.mkIf config.aria2.enable {
    programs.aria2 = {
      enable = true;
      settings = {
        dir = "${config.home.homeDirectory}/Downloads";

        # RPC (browser extension talks to this)
        enable-rpc = true;
        rpc-listen-all = false;
        rpc-listen-port = 6800;
        rpc-allow-origin-all = true;

        # resume downloads across restarts
        continue = true;
        input-file = sessionFile;
        save-session = sessionFile;
        save-session-interval = 60;

        # speed
        max-concurrent-downloads = 5;
        max-connection-per-server = 16;
        split = 16;
        min-split-size = "1M";
        file-allocation = "falloc";
      };
    };

    home.packages = [
      pkgs.ariang
    ];

    systemd.user.services.aria2 = {
      Unit = {
        Description = "aria2 download daemon (RPC)";
        After = [ "network-online.target" ];
      };
      Service = {
        ExecStartPre = "${prestart}";
        ExecStart = "${start}";
        Restart = "on-failure";
      };
      Install.WantedBy = [ "default.target" ];
    };
  };
}
