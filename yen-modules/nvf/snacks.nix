# vim snacks: snacks.nvim, optional dashboard header (`vim.headerFile`), picker keymaps, and dashboard toggles.
{ yen, lib, ... }:
let
  on = {
    enabled = true;
  };
in
{
  yen.aspects.vim-snacks = {
    at = yen.helpers.vimHas yen.vimFeature.snacks;
    nvf.vim.utility.snacks-nvim = {
      enable = true;
      setupOpts = {
        bigfile = on;
        dashboard = on;
        explorer = on;
        indent = on;
        input = on;
        notifier = on // {
          timeout = 3000;
        };
        picker = on;
        quickfile = on;
        scope = on;
        scroll = on;
        statuscolumn = on;
        words = on;
      };
    };
  };

  yen.aspects.vim-snacks-header = {
    at = yen.helpers.vimHas yen.vimFeature.snacks-header;
    nvf =
      { vim, ... }:
      lib.optionalAttrs (vim.headerFile != null) {
        vim.utility.snacks-nvim.setupOpts.dashboard.preset.header = builtins.readFile vim.headerFile;
      };
  };

  yen.aspects.vim-snacks-keys = {
    at = yen.helpers.vimHas yen.vimFeature.snacks-keys;
    nvf = import ./_keys.nix;
  };

  yen.aspects.vim-snacks-extras = {
    at = yen.helpers.vimHas yen.vimFeature.snacks-extras;
    nvf =
      { lib, ... }:
      {
        vim.utility.snacks-nvim.setupOpts.dashboard.sections = [
          {
            icon = " ";
            title = "Recent Files";
            section = "recent_files";
            indent = 1;
            height = 20;
          }
          {
            icon = " ";
            title = "Projects";
            section = "projects";
            indent = 1;
          }
          {
            icon = " ";
            title = "jj status";
            section = "terminal";
            enabled = lib.generators.mkLuaInline "function() return Snacks.git.get_root() ~= nil end";
            cmd = "jj --ignore-working-copy status --no-pager";
            ttl = 300;
            indent = 0;
          }
        ];
        vim.luaConfigRC.snacks-toggles = lib.nvim.dag.entryAfter [ "pluginConfigs" ] ''
          _G.dd = function(...) Snacks.debug.inspect(...) end
          _G.bt = function() Snacks.debug.backtrace() end
          vim.print = _G.dd
          Snacks.toggle.option("spell", { name = "Spelling" }):map("<leader>us")
          Snacks.toggle.option("wrap", { name = "Wrap" }):map("<leader>uw")
          Snacks.toggle.option("relativenumber", { name = "Relative Number" }):map("<leader>uL")
          Snacks.toggle.diagnostics():map("<leader>ud")
          Snacks.toggle.line_number():map("<leader>ul")
          Snacks.toggle.option("conceallevel", { off = 0, on = vim.o.conceallevel > 0 and vim.o.conceallevel or 2 }):map("<leader>uc")
          Snacks.toggle.treesitter():map("<leader>uT")
          Snacks.toggle.option("background", { off = "light", on = "dark", name = "Dark Background" }):map("<leader>ub")
          Snacks.toggle.inlay_hints():map("<leader>uh")
          Snacks.toggle.indent():map("<leader>ug")
          Snacks.toggle.dim():map("<leader>uD")
        '';
      };
  };
}
