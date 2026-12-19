{
  programs.nixvim.plugins.blink-cmp = {
    enable = true;

    settings = {
      completion = {
        accept.auto_brackets.enabled = true;
        ghost_text.enabled = true;
        documentation = {
          auto_show = true;
          window.border = "single";
        };
        menu = {
          border = "single";
          draw = {
            columns = [
              { __unkeyed-1 = "label"; }
              {
                __unkeyed-1 = "kind_icon";
                __unkeyed-2 = "kind";
                gap = 1;
              }
              { __unkeyed-1 = "source_name"; }
            ];
          };
        };
      };
      fuzzy = {
        prebuilt_binaries = {
          download = false;
          ignore_version_mismatch = true;
        };
      };
      appearance = {
        use_nvim_cmp_as_default = true;
      };
      keymap = {
        preset = "enter";
        "<Tab>" = [
          "select_next"
          "snippet_forward"
          "fallback"
        ];
        "<S-Tab>" = [
          "select_prev"
          "snippet_backward"
          "fallback"
        ];
      };
      signature = {
        enabled = true;
        window.border = "single";
      };
      sources = {
        default = [
          "lsp"
          "buffer"
          "path"
          "snippets"
        ];
        providers = {
          lsp.score_offset = 4;
        };
      };
    };
  };

  programs.nixvim.plugins.luasnip.enable = true;
  programs.nixvim.plugins.friendly-snippets.enable = true;
}
