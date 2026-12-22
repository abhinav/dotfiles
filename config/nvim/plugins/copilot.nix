{ config, lib, ... }:
{
  # The Nixpkgs plugin ships the existing Copilot server instead of downloading it at runtime.
  nixpkgs.config.allowUnfreePackages = [ "copilot-language-server" ];

  plugins.copilot-lua = {
    enable = true;
    # The environment can disable setup for this editor session.
    callSetup = false;
    settings = {
      server_opts_overrides = {
        settings = {
          telemetry = {
            telemetryLevel = "off";
          };
        };
      };
      # <C-e>/<Tab> accept, <M-.>/<M-,> cycle, and <C-c> dismisses.
      # Tab and cancellation are integrated with nvim-cmp in cmp/mappings.lua.
      suggestion = {
        enabled = true;
        auto_trigger = lib.nixvim.mkRaw ''vim.env.GITHUB_COPILOT_AUTO_TRIGGER == "1" or vim.env.GITHUB_COPILOT_AUTO_TRIGGER == "true"'';
        keymap = {
          accept = "<C-e>";
          next = "<M-.>";
          prev = "<M-,>";
        };
      };
      filetypes = {
        "*" = true; # Enable by default.
        help = false;
      };
    };

    luaConfig.content = ''
      local disabled = vim.env.GITHUB_COPILOT_DISABLED
      if disabled ~= '1' and disabled ~= 'true' then
        local settings = ${lib.nixvim.toLuaObject config.plugins.copilot-lua.settings}
        require('copilot').setup(settings)

        local Snacks = require('snacks')
        Snacks.toggle.new({
          id = 'github_copilot',
          name = 'GitHub CoPilot',
          get = function()
            if vim.b.copilot_suggestion_auto_trigger ~= nil then
              return vim.b.copilot_suggestion_auto_trigger
            end
            return settings.suggestion.auto_trigger
          end,
          set = function(state)
            vim.b.copilot_suggestion_auto_trigger = state
          end,
        }):map('<leader>uA')
      end
    '';
  };
}
