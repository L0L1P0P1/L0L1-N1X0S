{
  config,
  lib,
  pkgs,
  pkgsUnstable,
  ...
}:
{

  options = {
    zsh.enable = lib.mkEnableOption "enables zsh";
  };

  config = lib.mkIf config.zsh.enable {
    home = {
      shell.enableZshIntegration = true;
      shellAliases = {
        "spc" = "sudo -E proxychains4 -f /home/L0L1P0P/.proxychains.conf -q";
        "pc" = "proxychains4 -q";
        "ls" = "ls --color";
        "cd" = "z";
        "nv" = "nvim";
        ".." = "cd ../";
        "..." = "cd ../..";
      };
    };
    programs.zsh = {
      enable = true;
      enableCompletion = true;
      # use the cached dump (fast); fully rebuild it at most once a day
      completionInit = ''
        autoload -U compinit
        local -a _stale_dump=( ''${ZDOTDIR:-$HOME}/.zcompdump(N.mh+24) )
        if (( $#_stale_dump )); then compinit; else compinit -C; fi
        unset _stale_dump
      '';

      dotDir = "${config.xdg.configHome}/zsh";
      syntaxHighlighting = {
        enable = true;
      };
      autosuggestion = {
        enable = true;
      };
      localVariables = {
        TERM = "tmux-256color";
      };
      initContent =
        let
          zshConfigEarlyInit = lib.mkOrder 500 "bindkey -e";
          loadEnv = ''
            loadenv() {
              local env_file="''${1:-.env}"
              if [[ -f "$env_file" ]]; then
                set -a
                source "$env_file"
                set +a
                echo "Loaded environment variables from $env_file"
              else
                echo "Error: $env_file not found" >&2
                return 1
              fi
            }
          '';
          setProxy = ''
            setproxy() {
              if [ -z "$1" ]; then
                echo "Usage: setproxy <host:port>"
                return 1
              fi
              export http_proxy="http://$1"
              export https_proxy="http://$1"
              export HTTP_PROXY="http://$1"
              export HTTPS_PROXY="http://$1"
              echo "Proxy set to $1"
            }
          '';
          unsetProxy = ''
            unsetproxy() {
              unset http_proxy https_proxy HTTP_PROXY HTTPS_PROXY
              echo "Proxy Removed"
            }
          '';
          nixproxyOn = ''
            nixproxy-on() {
              local p="''${1:-$http_proxy}"
              sudo mkdir -p /run/systemd/system/nix-daemon.service.d
              printf '[Service]\nEnvironment="http_proxy=%s" "https_proxy=%s" "all_proxy=%s"\n' "$p" "$p" "$p" \
                | sudo tee /run/systemd/system/nix-daemon.service.d/proxy.conf >/dev/null
              sudo systemctl daemon-reload && sudo systemctl restart nix-daemon
            }
          '';
          nixproxyOff = ''
            nixproxy-off() {
              sudo rm -f /run/systemd/system/nix-daemon.service.d/proxy.conf
              sudo systemctl daemon-reload && sudo systemctl restart nix-daemon
            }
          '';
          seshFunc = ''
            s() {
              local session
              local fzf_args=(
                --ansi
                --no-sort
                --border-label ' sesh '
                --prompt '⚡  '
                --preview 'sesh preview {}'
              )

              # Only use fzf's --tmux popup if already inside a tmux session
              if [[ -z "$TMUX" ]]; then
                fzf_args+=(--no-tmux --height 60% --border)
              fi

              session=$(sesh list --icons | fzf "''${fzf_args[@]}")
              [[ -n "$session" ]] && sesh connect "$session"
            }
          '';
        in
        lib.mkMerge [
          zshConfigEarlyInit
          loadEnv
          setProxy
          unsetProxy
          nixproxyOff
          nixproxyOn
          seshFunc
        ];
    };

    programs.fd.enable = true;

    programs.ssh = {
      enable = true;
      enableDefaultConfig = false;
      settings."*" = {
        forwardAgent = false;
        compression = false;
        addKeysToAgent = "yes";
        serverAliveInterval = 0;
        serverAliveCountMax = 3;
        userKnownHostsFile = "~/.ssh/known_hosts";
        hashKnownHosts = false;
        controlPath = "~/.ssh/master-%r@%n:%p";
        controlMaster = "no";
        controlPersist = "no";
      };
    };

    services.ssh-agent.enable = true;

    programs.zoxide = {
      enable = true;
    };

    programs.git = {
      enable = true;
    };

    programs.dircolors = {
      enable = true;
      settings = {
        OTHER_WRITABLE = "01;34;04";
        ".sh" = "01;32";
        ".csh" = "01;32";
      };
    };

    programs.fzf = {
      enable = true;
      tmux.enableShellIntegration = true;

      package = pkgsUnstable.fzf;

      defaultCommand = "fd --type f";
      fileWidget.command = "fd --type f";
      defaultOptions = [
        "--tmux center,60%"
        "--layout reverse"
        "--inline-info"
        "--color=bg+:#32302f,bg:#282828,spinner:#89b482,hl:#ea6962,fg:#d4be98,header:#7daea3,info:#d8a657,pointer:#89b482,marker:#a9b665,fg+:#d4be98,prompt:#e78a4e,hl+:#ea6962"
        "--preview 'bat -n --color=always {}'"
        "--bind 'ctrl-/:change-preview-window(down|hidden|)'"
        "--bind 'ctrl-h:reload:fd --type f -H'"
      ];
      historyWidget.options = [
        "--bind 'ctrl-y:execute-silent(echo -n {2..} | xclip -selection clipboard)+abort'"
        "--color header:italic"
        "--header 'Press CTRL-Y to copy command into clipboard'"
        "--preview-window hidden"
      ];
      changeDirWidget.options = [ "--preview 'tree -C {}'" ];
    };

    programs.starship = {
      enable = true;
      configPath = "${config.xdg.configHome}/starship.toml";
      settings = {
        add_newline = true;
        command_timeout = 36000;
        format = ''
          [╭─](bold green) $directory$git_branch$git_commit$git_state$git_status$git_metrics$fill$all$cmd_duration$line_break
          [╰─](bold green) $jobs$username$hostname$character
        '';
        line_break = {
          disabled = true;
        };
        cmd_duration = {
          min_time = 800;
          show_milliseconds = false;
        };
        username = {
          show_always = true;
          format = "[$user]($style)";
          style_root = "italic bold red";
          style_user = "italic bold blue";
        };
        hostname = {
          format = "[@$hostname](italic bold blue) ";
          ssh_only = false;
        };
        git_commit = {
          commit_hash_length = 7;
          only_detached = false;
        };
        git_metrics.disabled = false;
        rust = {
          symbol = "󱘗 ";
        };
        golang = {
          symbol = " ";
          format = "[$symbol($version )($mod_version )]($style)";
        };
        character = {
          success_symbol = "[λ](bold green)";
          error_symbol = "[λ](bold red)";
        };
      };
    };

    programs.yazi = {
      enable = true;
      shellWrapperName = "y";
      extraPackages = with pkgs; [
        glow
        ouch
      ];
      settings = {
        opener = {
          play = [
            {
              run = "mpv %s";
              orphan = true;
              desc = "Play in mpv (playlist)";
            }
          ];
        };
        open = {
          prepend_rules = [
            {
              mime = "video/*";
              use = [
                "play"
                "reveal"
              ];
            }
            {
              mime = "audio/*";
              use = [
                "play"
                "reveal"
              ];
            }
          ];
        };
      };
      keymap = {
        mgr.prepend_keymap = [
          {
            run = [
              "shell -- echo %s | xclip -i -selection clipboard -t text/uri-list"
              "yank"
            ];
            on = "y";
            desc = "Yank selection to register and system clipbaord";
          }
          {
            on = "<C-n>";
            run = "shell -- dragon-drop -x -a -T %s";
            desc = "dragon-drop the current selection";
          }
          {
            on = "<C-m>";
            run = "shell -- dragon-drop -x -t | python3 -c \"import sys, urllib.parse; [print(urllib.parse.unquote(line.strip()).replace('file://', '')) for line in sys.stdin]\" | xargs -d '\\n' cp -t $(pwd)";
            desc = "Drop file in the current working directory";
          }
          {
            on = "!";
            run = "shell '$SHELL' --block";
            desc = "Open $SHELL here";
          }
        ];
      };
    };
  };
}
