{ lib, pkgs, ... }:

{
  imports = [
    ./options.nix
    ./keymaps.nix
    ./autocommands.nix
    ./performance.nix

    ./plugins/blink.nix
    ./plugins/bufferline.nix
    ./plugins/comment.nix
    ./plugins/conform.nix
    ./plugins/git.nix
    ./plugins/lint.nix
    ./plugins/lsp.nix
    ./plugins/lualine.nix
    ./plugins/markdown.nix
    ./plugins/mini.nix
    ./plugins/neotree.nix
    ./plugins/nix.nix
    ./plugins/noice.nix
    ./plugins/smartcolumn.nix
    ./plugins/snacks.nix
    ./plugins/telescope.nix
    ./plugins/theme.nix
    ./plugins/treesitter.nix
    ./plugins/trouble.nix
    ./plugins/undotree.nix
    ./plugins/vimtex.nix
    ./plugins/which-key.nix

    ./languages/bash.nix
    ./languages/cpp.nix
    ./languages/csharp.nix
    ./languages/css.nix
    ./languages/go.nix
    ./languages/html.nix
    ./languages/javascript.nix
    ./languages/json.nix
    ./languages/lua.nix
    ./languages/markdown.nix
    ./languages/nix.nix
    ./languages/python.nix
    ./languages/qml.nix
    ./languages/rust.nix
    ./languages/tex.nix
    ./languages/typescript.nix
    ./languages/yaml.nix
  ];

  home.sessionVariables = {
    EDITOR = lib.mkDefault "nvim";
    VISUAL = lib.mkDefault "nvim";
  };

  programs.nixvim.extraPackages = with pkgs; [
    fd
    git
    nix
    ripgrep
    wl-clipboard
    xclip
    xdg-utils
  ];
}
