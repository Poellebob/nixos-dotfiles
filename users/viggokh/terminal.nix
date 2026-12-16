{ pkgs, ... }:

{
  fonts.fontconfig.enable = true;
  home.packages = [ pkgs.nerd-fonts.jetbrains-mono ];

  programs.zellij.settings.terminal = {
    font = "JetBrainsMono Nerd Font";
    font_size = 13;
    opacity = 1.0;
    startup_mode = "windowed";
    copy_keys = [ "Ctrl Shift c" ];
    paste_keys = [ "Ctrl Shift v" ];

    # Match Catppuccin Mocha's Normal, Cursor, and :terminal colors in Neovim.
    theme = {
      background = "#1e1e2e";
      foreground = "#cdd6f4";
      cursor = "#f5e0dc";
      black = "#6c7086";
      red = "#f38ba8";
      green = "#a6e3a1";
      yellow = "#f9e2af";
      blue = "#89b4fa";
      magenta = "#f5c2e7";
      cyan = "#89dceb";
      white = "#cdd6f4";
      bright_black = "#7f849c";
      bright_red = "#f38ba8";
      bright_green = "#a6e3a1";
      bright_yellow = "#f9e2af";
      bright_blue = "#89b4fa";
      bright_magenta = "#f5c2e7";
      bright_cyan = "#89dceb";
      bright_white = "#cdd6f4";
    };
  };
}
