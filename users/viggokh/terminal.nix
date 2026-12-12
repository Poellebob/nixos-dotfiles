{ pkgs, ... }:

{
  fonts.fontconfig.enable = true;
  home.packages = [ pkgs.nerd-fonts.jetbrains-mono ];

  programs.kitty = {
    enable = true;
    package = pkgs.kitty;
    settings = {
      clear_all_shortcuts = true;
      shell_integration = "enabled";
      background_opacity = toString 0.8;
      font_family = "JetBrainsMono Nerd Font";
      font_size = toString 13.0;
      remember_window_size = false;
    };
    keybindings = {
      "ctrl+shift+c" = "copy_to_clipboard";
      "ctrl+shift+v" = "paste_from_clipboard";
    };
  };
}
