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

      conda
      cmake
      gcc
      go
      rustc
      cargo
      rustup
      rust-analyzer
      libpcap
      lua
      luarocks
      lua-language-server
      lua52Packages.lua-lsp
      nodejs_22
      postgres-language-server
      uv
    ];
  };
}
