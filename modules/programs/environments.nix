{
  config,
  lib,
  pkgs,
  ...
}:
{

  options = {
    environments.enable = lib.mkEnableOption "enables devenvs";
  };

  config = lib.mkIf config.environments.enable {
    environment.systemPackages = with pkgs; [

      # # libc++ clang. On Linux cc-wrapper only adds libc++'s -L via the nix
      # # setup hook (builds/shells), so add it + rpath for plain `clang++ foo.cpp`.
      (llvmPackages_latest.libcxxClang.override (old: {
        nixSupport = (old.nixSupport or { }) // {
          cc-ldflags = (old.nixSupport.cc-ldflags or [ ]) ++ [
            "-L${llvmPackages.libcxx}/lib"
            "-rpath"
            "${llvmPackages.libcxx}/lib"
          ];
        };
      }))
      llvmPackages_latest.clang-tools
      llvmPackages_latest.clang-manpages
      llvmPackages_latest.llvm-manpages
      llvmPackages_latest.lldb

      ansible
      cargo
      cmake
      conda
      gcc
      go
      libpcap
      lua
      lua-language-server
      lua52Packages.lua-lsp
      luarocks
      nodejs_22
      opentofu
      postgres-language-server
      python315
      rust-analyzer
      rustc
      rustup
      uv
    ];
  };
}
