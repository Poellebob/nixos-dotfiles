{ pkgs, ... }:

{
  programs.nixvim = {
    enable = true;

    luaLoader.enable = true;

    extraFiles."spell/da.utf-8.spl".source = "${pkgs.runCommand "neovim-spell-da" {
      nativeBuildInputs = [ pkgs.neovim-unwrapped ];
    } ''
      mkdir -p "$out/spell"
      nvim --headless -u NONE -i NONE \
        -c "mkspell $out/spell/da ${pkgs.hunspellDicts.da-dk}/share/hunspell/da_DK" \
        -c 'qa!'
      test -s "$out/spell/da.utf-8.spl"
    ''}/spell/da.utf-8.spl";

    clipboard = {
      register = "unnamedplus";
    };

    highlight.ExtraWhitespace.bg = "red";
    match.ExtraWhitespace = "\\s\\+$";

    colorschemes.catppuccin = {
      enable = true;
      settings.flavour = "mocha";
    };

    globals = {
      loaded_ruby_provider = 0;
      loaded_perl_provider = 0;
      loaded_python_provider = 0;
    };

    opts = {
      updatetime = 100;

      relativenumber = true;
      number = true;
      hidden = true;
      mouse = "a";
      mousemodel = "extend";
      splitbelow = true;
      splitright = true;

      swapfile = false;
      modeline = true;
      modelines = 100;
      undofile = true;
      incsearch = true;
      ignorecase = true;
      smartcase = true;
      cursorline = true;
      signcolumn = "yes";
      colorcolumn = "100";
      laststatus = 3;
      fileencoding = "utf-8";
      termguicolors = true;
      winblend = 0;
      pumblend = 0;
      winborder = "single";

      title = true;
      spelllang = [ "en_us" "da" ];
      spell = true;
      wrap = false;

      tabstop = 2;
      shiftwidth = 2;
      softtabstop = 2;
      expandtab = true;
      autoindent = true;
      listchars.tab = "  ";

      foldlevel = 99;
      foldcolumn = "1";
      foldenable = true;
      foldlevelstart = -1;
      fillchars = {
        horiz = "━";
        horizup = "┻";
        horizdown = "┳";
        vert = "┃";
        vertleft = "┫";
        vertright = "┣";
        verthoriz = "╋";

        eob = " ";
        diff = "╱";

        fold = " ";
        foldopen = "";
        foldclose = "";

        msgsep = "‾";
      };

      lazyredraw = false;
      synmaxcol = 240;
      showmatch = true;
      matchtime = 1;
      startofline = true;
      report = 9001;

      statuscolumn = "%{%v:lua.MinimaStatusColumn()%}";
    };
  };

  programs.nixvim.extraConfigLuaPre = ''
    function _G.MinimaStatusColumn()
      local lnum = vim.v.lnum
      local cur = vim.fn.line(".")

      local fold = " "
      if vim.fn.foldlevel(lnum) > 0 then
        if vim.fn.foldclosed(lnum) == lnum then
          fold = "\u{f460}"
        elseif vim.fn.foldlevel(lnum - 1) < vim.fn.foldlevel(lnum) then
          fold = "\u{f47c}"
        else
          fold = "│"
        end
      end

      local show_num = vim.wo.number or vim.wo.relativenumber
      local n = lnum
      if vim.wo.relativenumber and lnum ~= cur then
        n = math.abs(lnum - cur)
      end
      local digits = show_num and tostring(n) or ""
      local pad = string.rep(" ", math.max(0, vim.wo.numberwidth - #digits - 1))
      local hl = (lnum == cur and show_num) and "%#CursorLineNr#" or "%#LineNr#"

      return fold .. " %=" .. hl .. pad .. digits .. "%* %s "
    end
  '';
}
