{
  programs.nixvim = {
    plugins.vimtex = {
      enable = true;
      # Use the same TeX Live tools on PATH as the shell.
      texlivePackage = null;
      settings = {
        view_method = "zathura_simple";
        # The Nix wrapper hides the real binary's libsynctex link from ldd.
        view_zathura_check_libsynctex = 0;
      };
    };

    autoCmd = [
      {
        event = "FileType";
        pattern = [
          "tex"
          "plaintex"
        ];
        desc = "LaTeX buffer keymaps";
        callback.__raw = ''
          function(event)
            local mappings = {
              { "ll", "VimtexCompile", "LaTeX compile (toggle)" },
              { "lv", "VimtexView", "LaTeX view PDF / forward search" },
              { "le", "VimtexErrors", "LaTeX errors" },
              { "lt", "VimtexTocToggle", "LaTeX table of contents" },
              { "lk", "VimtexStop", "LaTeX stop compilation" },
              { "lc", "VimtexClean", "LaTeX clean auxiliary files" },
              { "li", "VimtexInfo", "LaTeX project info" },
            }
            for _, mapping in ipairs(mappings) do
              vim.keymap.set("n", "<localleader>" .. mapping[1], "<cmd>" .. mapping[2] .. "<CR>", {
                buffer = event.buf,
                silent = true,
                desc = mapping[3],
              })
            end
          end
        '';
      }
    ];
  };
}
