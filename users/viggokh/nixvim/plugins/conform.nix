{
  programs.nixvim.plugins.conform-nvim = {
    enable = true;

    settings = {
      notify_on_error = true;
      format_on_save = {
        lsp_format = "fallback";
      };
    };
  };
}
