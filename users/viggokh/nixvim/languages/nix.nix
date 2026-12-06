{ lib, pkgs, ... }:

{
  programs.nixvim.plugins = {
    lsp.servers.nixd = {
      enable = true;
      settings = {
        nixpkgs.expr = "import ${pkgs.path} { }";
        formatting.command = [ "${lib.getExe pkgs.nixfmt}" ];
      };
    };

    lint.linters.deadnix.cmd = lib.getExe pkgs.deadnix;
    lint.lintersByFt.nix = [ "deadnix" ];

    conform-nvim.settings.formatters_by_ft.nix = [ "nixfmt-rfc-style" ];
    conform-nvim.settings.formatters."nixfmt-rfc-style".command = lib.getExe pkgs.nixfmt-rfc-style;
  };
}
