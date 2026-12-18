{ lib, pkgs, ... }:

let
  latexindentSettings = pkgs.writeText "latexindent.yaml" ''
    defaultIndent: "  "
    lookForAlignDelims:
      tabular:
        alignDoubleBackSlash: 0
        alignRowsWithoutMaxDelims: 0
    modifyLineBreaks:
      textWrapOptions:
        columns: 120
        removeBlockLineBreaks: 0
        blocksFollow:
          other: '\R'
        # Keep lines with alignment delimiters intact for the alignment pass.
        blocksBeginWith:
          A-Z: 0
          a-z: 0
          other: '(?![^\r\n]*(?<!\\)&)\S'
  '';
in
{
  programs.nixvim = {
    lsp.servers.ltex_plus = {
      enable = true;
      config.settings.ltex.loadLangs = [ "en-US" ];
    };

    plugins.conform-nvim.settings = {
      formatters_by_ft = {
        tex = [ "latexindent" ];
        plaintex = [ "latexindent" ];
      };
      formatters.latexindent = {
        command = lib.getExe pkgs.texlivePackages.latexindent;
        prepend_args = [
          "-m"
          "-g=/dev/null"
          "-l=${latexindentSettings}"
        ];
      };
    };
  };
}
