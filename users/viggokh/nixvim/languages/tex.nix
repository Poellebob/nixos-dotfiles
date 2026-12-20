{ lib, pkgs, ... }:

let
  texFiletypes = [
    "tex"
    "plaintex"
    "context"
  ];

  indent = "  ";
  columns = 120;
  latexindentSettings = pkgs.writeText "latexindent.yaml" ''
    defaultIndent: "${indent}"
    lookForAlignDelims:
      tabular: 0
    modifyLineBreaks:
      textWrapOptions:
        columns: ${toString columns}
        removeBlockLineBreaks: 0
        blocksFollow:
          other: '\R'
        # Leave table delimiters in place for the table formatter.
        blocksBeginWith:
          A-Z: 0
          a-z: 0
          other: '(?![^\r\n]*(?<!\\)&)\S'
  '';
  latexFormatter = pkgs.writeShellScript "format-latex" ''
    set -o pipefail
    ${lib.getExe pkgs.texlivePackages.latexindent} -m -g=/dev/null -l=${latexindentSettings} "$@" |
      ${lib.getExe pkgs.python3} ${./format-tabular.py} ${toString (builtins.stringLength indent)} ${toString columns}
  '';
in
{
  programs.nixvim = {
    lsp.servers.ltex_plus = {
      enable = true;
      config.settings.ltex = {
        language = "auto";
        loadLangs = [
          "en-US"
          "da-DK"
        ];
        latex.commands."\\texttt{}" = "ignore";
      };
    };

    plugins.treesitter = {
      highlight.disable = texFiletypes;
      indent.disable = texFiletypes;
      folding.disable = texFiletypes;
    };

    # Include VimTeX's command, label, and citation completions in Blink's menu.
    plugins.blink-cmp.settings.sources.per_filetype.tex.__raw = "{ inherit_defaults = true, 'omni' }";

    plugins.conform-nvim.settings = {
      formatters_by_ft = {
        tex = [ "latexindent" ];
        plaintex = [ "latexindent" ];
      };
      formatters.latexindent = {
        command = toString latexFormatter;
        # Format with the full table context; Conform limits edits to the selection.
        range_args = false;
      };
    };
  };
}
