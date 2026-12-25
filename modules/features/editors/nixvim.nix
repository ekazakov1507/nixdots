{ inputs, ... }:
{
  flake.nixosModules.nixvim = { pkgs, ... }: {
    imports = [ inputs.nixvim.nixosModules.nixvim ];

    # Keep development tools available in the user's shell too.
    home-manager.users.user.home.packages = with pkgs; [
      fd
      fzf
      gcc
      lazygit
      lua-language-server
      nil
      nixfmt
      nodejs
      ripgrep
      shfmt
      statix
      stylua
      tree-sitter
    ];

    programs.nixvim = {
      enable = true;
      defaultEditor = true;
      viAlias = true;
      vimAlias = true;

      # Use the packaged configuration even if an old LazyVim config exists.
      wrapRc = true;
      impureRtp = false;

      imports = [
        ({ config, pkgs, ... }: {
          globals = {
            mapleader = " ";
            maplocalleader = " ";
          };

          opts = {
            number = true;
            relativenumber = true;
            cursorline = true;
            signcolumn = "yes";
            termguicolors = true;
            scrolloff = 8;
            sidescrolloff = 8;
            wrap = false;
            ignorecase = true;
            smartcase = true;
            incsearch = true;
            expandtab = true;
            shiftwidth = 2;
            tabstop = 2;
            splitbelow = true;
            splitright = true;
            undofile = true;
            timeoutlen = 700;
            winblend = 0;
            pumblend = 0;
          };

          # Match Kitty's dark appearance and keep UI text easy to distinguish.
          colorschemes.tokyonight = {
            enable = true;
            settings = {
              style = "night";
              transparent = false;
            };
          };

          highlightOverride = {
            Normal = {
              fg = "#edf4ef";
              bg = "#111820";
            };
            NormalFloat = {
              fg = "#edf4ef";
              bg = "#192532";
            };
            FloatBorder = {
              fg = "#ffdf6c";
              bg = "#192532";
            };
            Comment = {
              fg = "#a5b4c4";
              italic = false;
            };
            CursorLine = {
              bg = "#253545";
            };
            CursorLineNr = {
              fg = "#ffdf6c";
              bold = true;
            };
            LineNr.fg = "#a5b4c4";
            Visual = {
              fg = "#ffffff";
              bg = "#365775";
            };
          };

          diagnostic.settings = {
            severity_sort = true;
            underline = true;
            virtual_text = true;
            float.border = "rounded";
          };

          # Nix supplies plugins, parsers and executable dependencies.
          plugins = {
            web-devicons.enable = true;
            which-key.enable = true;
            lualine.enable = true;
            neo-tree.enable = true;
            telescope.enable = true;
            blink-cmp.enable = true;
            gitsigns.enable = true;
            lazygit.enable = true;
            lsp.enable = true;

            treesitter = {
              enable = true;
              highlight.enable = true;
              grammarPackages = with config.plugins.treesitter.package.builtGrammars; [
                bash
                json
                lua
                markdown
                markdown_inline
                nix
                regex
                toml
                vim
                vimdoc
                yaml
              ];
            };

            conform-nvim = {
              enable = true;
              settings.formatters_by_ft = {
                nix = [ "nixfmt" ];
                lua = [ "stylua" ];
                sh = [ "shfmt" ];
              };
            };

            lint = {
              enable = true;
              lintersByFt.nix = [ "statix" ];
              lintersByFt.sh = [ "shellcheck" ];
            };
          };

          lsp = {
            servers = {
              nil_ls.enable = true;
              lua_ls.enable = true;
            };

            keymaps = [
              {
                key = "gd";
                lspBufAction = "definition";
                options.desc = "Go to definition";
              }
              {
                key = "gr";
                lspBufAction = "references";
                options.desc = "Find references";
              }
              {
                key = "K";
                lspBufAction = "hover";
                options.desc = "Documentation";
              }
              {
                key = "<leader>cr";
                lspBufAction = "rename";
                options.desc = "Rename symbol";
              }
              {
                key = "<leader>ca";
                lspBufAction = "code_action";
                options.desc = "Code action";
              }
            ];
          };

          extraPackages = with pkgs; [
            fd
            ripgrep
            nixfmt
            shellcheck
            shfmt
            statix
            stylua
          ];

          # Space is the leader; use familiar LazyVim-style commands.
          keymaps = [
            {
              mode = "n";
              key = "<leader>e";
              action = "<cmd>Neotree toggle<cr>";
              options.desc = "File explorer";
            }
            {
              mode = "n";
              key = "<leader>ff";
              action = "<cmd>Telescope find_files<cr>";
              options.desc = "Find files";
            }
            {
              mode = "n";
              key = "<leader><space>";
              action = "<cmd>Telescope find_files<cr>";
              options.desc = "Find files";
            }
            {
              mode = "n";
              key = "<leader>sg";
              action = "<cmd>Telescope live_grep<cr>";
              options.desc = "Search text";
            }
            {
              mode = "n";
              key = "<leader>fb";
              action = "<cmd>Telescope buffers<cr>";
              options.desc = "Find buffers";
            }
            {
              mode = "n";
              key = "<leader>fr";
              action = "<cmd>Telescope oldfiles<cr>";
              options.desc = "Recent files";
            }
            {
              mode = "n";
              key = "<leader>gg";
              action = "<cmd>LazyGit<cr>";
              options.desc = "LazyGit";
            }
            {
              mode = "n";
              key = "<leader>cf";
              action.__raw = "function() require('conform').format({ lsp_format = 'fallback' }) end";
              options.desc = "Format buffer";
            }
            {
              mode = "n";
              key = "<leader>cd";
              action.__raw = "vim.diagnostic.open_float";
              options.desc = "Line diagnostics";
            }
            {
              mode = "n";
              key = "<leader>xx";
              action = "<cmd>Telescope diagnostics<cr>";
              options.desc = "Project diagnostics";
            }
            {
              mode = "n";
              key = "<S-h>";
              action = "<cmd>bprevious<cr>";
              options.desc = "Previous buffer";
            }
            {
              mode = "n";
              key = "<S-l>";
              action = "<cmd>bnext<cr>";
              options.desc = "Next buffer";
            }
          ];
        })
      ];
    };
  };
}
