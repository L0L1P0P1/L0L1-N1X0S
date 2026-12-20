{
  config,
  lib,
  pkgs,
  pkgsUnstable,
  inputs,
  ...
}:
{

  options = {
    nixvim.enable = lib.mkEnableOption "enables nixvim";
    nixvim.molten-notebook = lib.mkOption {
      description = "enables molten and other plugins for jupyter notebook in nvim";
      type = lib.types.bool;
      default = true;
    };
    nixvim.obsidianWorkspaces = lib.mkOption {
      description = "Obsidian Workspaces for obsidian.nvim";
      type = lib.types.listOf (lib.types.attrsOf lib.types.anything);
      default = [ ];
    };
  };

  imports = [
    ./keymaps.nix
    ./alpha.nix
    ./lsp.nix
    ./molten-notebook.nix
  ];

  config = lib.mkIf config.nixvim.enable {

    programs.nixvim = {
      enable = true;
      enableMan = true;

      nixpkgs.source = inputs.nixpkgs;

      # Performance
      luaLoader.enable = true;
      performance = {
        byteCompileLua = {
          enable = true;
          nvimRuntime = true;
          configs = true;
          plugins = true;
        };

        # WARN combinePlugins can be very problematic often, I'm keeping it on since
        # it is working for now but if it gets any worse I'll leave it be.
        combinePlugins = {
          enable = true;
          standalonePlugins = [
            "nvim-treesitter"
            "avante.nvim"
            "obsidian.nvim"
            "molten-nvim"
            "friendly-snippets" # luasnip/blink need its snippet files standalone
            # doc/recipes.md collides with blink.cmp
            config.programs.nixvim.plugins.oil.package
            # doc/news.txt collides with mega.logging
            "mega.cmdparse"
            # lua/lualine/themes/gruvbox-material.lua collides with lualine
            config.programs.nixvim.colorschemes.gruvbox-material.package
            # its help files use a different encoding (E670 when generating tags)
            config.programs.nixvim.plugins.markview.package
          ];
        };
      };

      # Color Schemes
      colorschemes.gruvbox-material = {
        enable = true;

        settings = {
          enable_bold = 1;
          enable_italic = 1;
          diagnostic_virtual_text = "colored";
        };
      };

      # Options
      opts = {
        exrc = true;
        number = true;
        relativenumber = true;
        expandtab = true;
        shiftwidth = 4;
        tabstop = 4;
        fillchars.eob = " ";

        foldlevel = 99;
        updatetime = 250;
      };

      globals = {
        mapleader = " ";
      };

      filetype.pattern = {
        ".*.jinja" = "jinja";
        ".*.jinja2" = "jinja";
        ".*.j2" = "jinja";
      };

      autoCmd = [
        {
          command = "set shiftwidth=2 tabstop=2";
          event = [
            "BufEnter"
            "BufWinEnter"
          ];
          pattern = [
            "*.json"
            "*.jsonc"
            "*.dart"
            "*.c"
            "*.cpp"
            "*.h"
            "*.md"
          ];
        }
      ];

      # Plugins
      plugins = {
        lz-n.enable = true;

        gitsigns.enable = true;
        neoscroll.enable = false;
        nix.enable = true;
        nvim-autopairs.enable = true;
        tmux-navigator.enable = true;
        vim-dadbod-completion.enable = true;
        vim-dadbod-ui.enable = true;
        vim-dadbod.enable = true;
        web-devicons.enable = true;

        diffview = {
          enable = true;
          lazyLoad.settings.cmd = [
            "DiffviewOpen"
            "DiffviewFileHistory"
            "DiffviewClose"
            "DiffviewToggleFiles"
          ];
        };

        fugit2 = {
          enable = true;
          settings = {
            external_diffview = true;
            libgit2_path = "${pkgs.libgit2}/lib/libgit2${pkgs.stdenv.hostPlatform.extensions.sharedLibrary}";
          };
        };

        smear-cursor = {
          enable = true;
          settings = {
            distance_stop_animating_vertical_bar = 0.2;
            hide_target_hack = false;
            stiffness = 0.8;
            trailing_stiffness = 0.75;
            stiffness_insert_mode = 0.90;
            trailing_stiffness_insert_mode = 0.90;
            damping = 0.95;
            damping_insert_mode = 0.95;
            distance_stop_animating = 0.5;
            time_interval = 8;
          };
        };

        fzf-lua = {
          enable = true;
          luaConfig.post = "require('fzf-lua').register_ui_select()";
        };

        presence = {
          enable = false;
          package = pkgs.vimPlugins.presence-nvim;
        };

        noice = {
          enable = true;
          settings = {
            views = {
              cmdline_popup = {
                border = {
                  style = "none";
                  padding = [
                    1
                    2
                  ];
                };
                win_options = {
                  winhighlight = "NormalFloat:NormalFloat,FloatBorder:FloatBorder";
                };
              };
            };
          };
        };

        oil = {
          enable = true;
          settings = {
            columns = [
              "permissions"
              "size"
              "mtime"
              "icon"
            ];
            keymaps = {
              "<C-l>" = false;
              "<C-h>" = false;
              "<C-s>" = false;
              "<C-r>" = "actions.refresh";
              "<leader>y." = "actions.copy_entry_path";
              "<leader>v" = {
                __unkeyed-1 = "actions.select";
                opts.vertical = true;
              };
              "<leader>x" = {
                __unkeyed-1 = "actions.select";
                opts.horizontal = true;
              };
              "<leader>ff" = {
                __unkeyed-1.__raw = ''
                  function()
                    require("fzf-lua").files({
                      cwd = require("oil").get_current_dir()
                    })
                  end
                '';
                desc = "Find files in the current directory";
              };
            };

            skip_confirm_for_simple_edits = true;
            view_options = {
              show_hidden = false;
            };
            win_options = {
              signcolumn = "yes:2";
            };
          };
        };

        oil-git-status = {
          enable = true;
          settings = {
            show_ignored = true;
          };
        };

        which-key = {
          enable = true;
          settings.delay = 400;
        };

        bufferline = {
          enable = true;
        };

        markview = {
          enable = true;
          lazyLoad.settings.ft = [
            "markdown"
            "quarto"
            "rmd"
          ];
          settings = {
            preview = {
              # markview renders typst by default too, which makes .typ editing laggy
              filetypes = [
                "markdown"
                "quarto"
                "rmd"
              ];
              hybrid_modes = [
                "n"
              ];
              icon_provider = "devicons";
            };
            latex = {
              enable = true;
              blocks = {
                enable = true;
                hl = "MarkviewPalette6Fg";
              };
              inlines = {
                enable = true;
                hl = "MarkviewPalette6Fg";
              };
            };
            markdown = {
              code_blocks = {
                enable = true;
                style = "block";
                min_width = 60;
              };
            };
          };
        };

        obsidian = {
          enable = true;
          package = pkgsUnstable.vimPlugins.obsidian-nvim;
          lazyLoad.settings.ft = "markdown";
          settings = {
            "legacy_commands" = false;
            frontmatter.enabled = false;
            new_notes_location = "current_dir";
            completion = {
              blink-cmp = true;
            };
            templates.folder = "Templates";
            workspaces = config.nixvim.obsidianWorkspaces;
          };
        };

        notify = {
          enable = false;
          settings = {
            background_colour = "#000000";
            render = "wrapped-compact";
            fps = 60;
            stages = "slide";
          };
        };

        lualine = {
          enable = true;
          package = pkgs.vimPlugins.lualine-nvim;
          settings = {
            options = {
              disabled_filetypes = [
                "NvimTree"
                "AvanteTodos"
                "Avante"
              ];
              ignore_focus = [ "NvimTree" ];
              section_separators = {
                left = "";
                right = "";
              };
            };
          };
        };

        vimtex = {
          enable = true;
          settings = {
            view_method = "sioyek";
            texlivePackage = pkgs.texliveFull;
            tex_path = "/run/current-system/sw/bin/latexmk";
            compiler_method = "latexmk";
            compiler_latexmk = {
              executable = "/run/current-system/sw/bin/latexmk";
              options = [
                "-verbose"
                "-file-line-error"
                "-synctex=1"
                "-interaction=nonstopmode"
                "-xelatex"
              ];
            };
          };
        };

        indent-blankline = {
          enable = true;
          settings = {
            indent.char = "┊";
            scope = {
              enabled = true;
              show_end = true;
              show_exact_scope = true;
              show_start = true;
            };
          };
        };

        treesitter = {
          enable = true;
          package = pkgs.vimPlugins.nvim-treesitter;
          highlight = {
            enable = true;
            enableVimSyntax = false; # no double highlighting with regex syntax
            # skip treesitter highlighting for huge files
            disable.__raw = ''
              function(_, buf, _)
                local ok, stats = pcall(vim.uv.fs_stat, vim.api.nvim_buf_get_name(buf))
                return ok and stats ~= nil and stats.size > 200 * 1024
              end
            '';
          };
          indent.enable = true;
          folding.enable = true;
          nixGrammars = true;
          grammarPackages = with config.programs.nixvim.plugins.treesitter.package.builtGrammars; [
            bash
            c
            cpp
            dart
            go
            html
            jinja
            jinja_inline
            json
            latex
            lua
            markdown
            markdown_inline
            nix
            python
            query
            regex
            rust
            sql
            terraform
            toml
            typst
            vim
            vimdoc
            yaml
          ];
        };

        luasnip = {
          enable = true;
          fromVscode = [
            { }
          ];
          filetypeExtend = {
            quarto = [ "markdown" ];
          };
          settings.enable_autosnippets = true;
        };

        friendly-snippets = {
          enable = true;
          package = pkgsUnstable.vimPlugins.friendly-snippets;
        };

        typst-preview = {
          enable = true;
          lazyLoad.settings = {
            ft = "typst";
            cmd = [ "TypstPreview" ];
          };
        };

        avante = {
          enable = true;
          lazyLoad.settings = {
            cmd = [
              "AvanteAsk"
              "AvanteChat"
              "AvanteToggle"
              "AvanteEdit"
              "AvanteFocus"
            ];
            keys = [
              "<leader>aa"
              "<leader>ae"
              "<leader>at"
            ];
          };

          settings = {
            mode = "agentic";

            behaviour = {
              minimize_diff = true;
              enable_cursor_planning_mode = false;
              auto_approve_tool_permissions = false;
              auto_apply_diff_after_generation = false;
            };

            auto_suggestions_provider = "llama-cpp";
            diff = {
              autojump = true;
              debug = false;
              list_opener = "copen";
            };
            highlights = {
              diff = {
                current = "DiffText";
                incoming = "DiffAdd";
              };
            };
            hints = {
              enabled = true;
            };
            mappings = {
              diff = {
                both = "cb";
                next = "]x";
                none = "c0";
                ours = "co";
                prev = "[x";
                theirs = "ct";
              };
            };
            provider = "llama-cpp";
            providers = {
              llama-cpp = {
                __inherited_from = "openai";
                endpoint = "http://127.0.0.1:6007/v1";
                model = "gemma-4-12B-finetuned";
                api_key_name = "";
                disable_tools = false;

                extra_request_body = {
                  max_tokens = 8192;
                  temperature = 1.0;
                };
              };
            };
            windows = {
              sidebar_header = {
                align = "center";
                rounded = true;
              };
              width = 30;
              wrap = true;
            };
          };
        };

        blink-cmp = {
          enable = true;
          settings = {
            keymap = {
              "<C-k>" = [
                "select_prev"
                "fallback"
              ];
              "<C-j>" = [
                "select_next"
                "fallback"
              ];
              "<Up>" = [
                "select_prev"
                "fallback"
              ];
              "<Down>" = [
                "select_next"
                "fallback"
              ];
              "<C-b>" = [
                "scroll_documentation_up"
                "scroll_signature_up"
                "fallback"
              ];
              "<C-f>" = [
                "scroll_documentation_down"
                "scroll_signature_down"
                "fallback"
              ];
              "<C-c>" = [
                "show"
                "hide"
                "fallback"
              ];
              "<C-q>" = [
                "show_documentation"
                "hide_documentation"
                "fallback"
              ];
              "<C-y>" = [
                "select_and_accept"
                "fallback"
              ];
              "<C-e>" = [
                "hide"
                "fallback"
              ];
              "<S-Tab>" = [
                "snippet_backward"
                "fallback"
              ];
              "<Tab>" = [
                "snippet_forward"
                "fallback"
              ];
              "<C-s>" = [
                "show_signature"
                "hide_signature"
                "fallback"
              ];
            };
            completion = {
              ghost_text.enabled = true;
              documentation = {
                auto_show = true;
                auto_show_delay_ms = 200;
              };
            };
            snippets = {
              preset = "luasnip";
            };
            sources = {
              default = [
                "lsp"
                "path"
                "snippets"
                "dadbod"
                # "obsidian"
                # "obsidian_tags"
              ];
              per_filetype = {
                sql = [
                  "lsp"
                  "dadbod"
                  "snippets"
                ];
              };
              providers = {
                dadbod = {
                  name = "dadbod";
                  module = "vim_dadbod_completion.blink";
                };
              };
            };
            signature.enabled = true;
          };
        };
      };

      extraPlugins = [
        (pkgs.vimUtils.buildVimPlugin {
          name = "luasnip-latex-snippets";
          src = pkgs.fetchFromGitHub {
            owner = "iurimateus";
            repo = "luasnip-latex-snippets.nvim";
            rev = "57e4330f967da6ac64bf9b05b06ecb3c4a120ec3";
            hash = "sha256-JziRu7Ff0SaF6o/Ubfpx1FWb+k/Qywckp9oI9wUsvfA=";
          };
          doCheck = false;
        })
      ];

      extraConfigLuaPost = ''
        require("luasnip-latex-snippets").setup({
          use_treesitter = true,
          allow_on_markdown = true,
        })
      '';

    };
  };
}
