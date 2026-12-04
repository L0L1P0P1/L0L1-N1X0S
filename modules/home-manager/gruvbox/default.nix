{
  lib,
  config,
  pkgs,
  ...
}:
let
  gruvbox-gtk-theme = pkgs.gruvbox-gtk-theme.override {
    colorVariants = [ "dark" ];
    sizeVariants = [ "compact" ];
    themeVariants = [ "teal" ];
    tweakVariants = [
      "medium"
      "macos"
      "float"
    ];
  };
  gruvbox-plus-icons =
    (pkgs.gruvbox-plus-icons.override {
      folder-color = "pistachio";
    }).overrideAttrs
      (old: {
        postInstall = (old.postInstall or "") + ''
          sed -i 's/^Inherits=.*/Inherits=hicolor/' $out/share/icons/Gruvbox-Plus-Dark/index.theme
          sed -i 's/^Inherits=.*/Inherits=hicolor/' $out/share/icons/Gruvbox-Plus-Light/index.theme

          # Force app icons at any size (including 4ch on low-DPI) to use full-color scalable SVGs
          for theme in Gruvbox-Plus-Dark Gruvbox-Plus-Light; do
            rm -rf "$out/share/icons/$theme/apps/"{16,22,24,32}
            for sz in 16 22 24 32; do
              ln -s scalable "$out/share/icons/$theme/apps/$sz"
            done
            gtk-update-icon-cache -f "$out/share/icons/$theme"
          done
        '';
      });
in
{

  options = {
    gruvbox.enable = lib.mkEnableOption "enables gruvbox themes for gtk and QT";
  };

  config = lib.mkIf config.gruvbox.enable {
    gtk = {
      enable = true;
      iconTheme = {
        package = gruvbox-plus-icons;
        name = "Gruvbox-Plus-Dark";
      };
      gtk4.theme = config.gtk.theme;
      theme = {
        name = "Gruvbox-Teal-Dark-Compact-Medium";
        package = gruvbox-gtk-theme;
      };
    };

    qt = {
      enable = true;
      platformTheme.name = "qtct";
      style.name = "kvantum";
    };

    home.packages = with pkgs; [
      kdePackages.qqc2-desktop-style
      lxappearance
    ];

    xdg.configFile = {
      "Kvantum/Gruvbox-Dark-Brown".source = ./Gruvbox-Dark-Brown;
      "Kvantum/kvantum.kvconfig".text = "theme=Gruvbox-Dark-Brown";
    };

    home.sessionVariables = {
      QT_QPA_PLATFORMTHEME = lib.mkForce "qt6ct";
    };
  };
}
