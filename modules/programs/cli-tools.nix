{
  pkgs,
  pkgsUnstable,
  lib,
  config,
  ...
}:
{

  options = {
    cli-tools.enable = lib.mkEnableOption "Enables cli-tools";
  };

  config = lib.mkIf config.cli-tools.enable {
    environment.systemPackages =
      (with pkgs; [
        # quarto
        aria2
        bat
        bluetuith
        brightnessctl
        btop
        btrfs-progs
        coreutils-full
        dig
        dmenu
        dnsmasq
        dragon-drop
        drill
        dua
        feh
        ffmpeg
        gh
        ghostscript
        git
        gnumake
        htop
        iftop
        iwd
        jq
        keychain
        killall
        ldns
        libnotify
        man-pages
        man-pages-posix
        masscan
        massdns
        mlocate
        net-tools
        nethogs
        nitch
        nix-index
        nix-tree
        nixfmt
        nixpkgs-manual
        nixpkgs-review
        nmap
        ntfs3g
        pandoc
        pkg-config
        powertop
        rar
        ripgrep
        speedtest-go
        sqlite
        starship
        stdman
        stdmanpages
        stow
        tealdeer
        tree
        tree-sitter
        unzip
        wget
        whois
        ltrace
        gdb
        gef
        xev
        xxd
        xkbmon
        yt-dlp
        zdns
        zip
        zmap
      ])
      ++ (with pkgsUnstable; [
        nox
      ]);
  };
}
