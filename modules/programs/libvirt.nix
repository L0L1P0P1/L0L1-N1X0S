{
  config,
  lib,
  pkgs,
  ...
}:
{
  options.libvirtd = {
    enable = lib.mkEnableOption "enables libvirtd";
  };

  config = lib.mkIf config.libvirtd.enable {
    virtualisation.libvirtd = {
      enable = true;
      qemu = {
        package = pkgs.qemu_kvm;
        runAsRoot = true;
        swtpm.enable = true;
      };
    };
    programs.virt-manager.enable = true;
    environment.systemPackages = [ pkgs.gnome-boxes ];
  };
}
