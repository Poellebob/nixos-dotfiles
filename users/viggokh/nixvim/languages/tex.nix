{ lib, pkgs, ... }:

{
  programs.nixvim = {
    lsp.servers.ltex_plus = {
      enable = true;
      config.settings.ltex.loadLangs = [ "en-US" ];
    };

    plugins.conform-nvim.settings = {
      formatters_by_ft = {
        tex = [ "tex-fmt" ];
        plaintex = [ "tex-fmt" ];
      };
      formatters."tex-fmt" = {
        command = lib.getExe pkgs.tex-fmt;
        prepend_args = [
          "--format-tables"
          "--nowrap"
        ];
      };
    };
  };
}
