{
  config,
  lib,
  pkgs,
  ...
}:

let
  kittySessions = lib.escapeShellArg "${config.xdg.dataHome}/kitty/sessions";
in
{
  fonts.fontconfig.enable = true;
  home.packages = [ pkgs.nerd-fonts.jetbrains-mono ];

  programs.kitty = {
    enable = true;
    package = pkgs.kitty;
    shellIntegration.enableZshIntegration = true;

    settings = {
      clear_all_shortcuts = true;
      background_opacity = toString 0.8;
      enabled_layouts = "splits";
      font_family = "JetBrainsMono Nerd Font";
      font_size = toString 13.0;
      remember_window_size = false;
    };
    keybindings = {
      "ctrl+shift+c" = "copy_to_clipboard";
      "ctrl+shift+v" = "paste_from_clipboard";

      "ctrl+shift+s" = "save_as_session --save-only --base-dir ${kittySessions}";
      "ctrl+shift+o" = "goto_session ${kittySessions}";
      "ctrl+shift+t" = "new_tab_with_cwd";
      "ctrl+shift+enter" = "launch --cwd=current --location=vsplit";
      "ctrl+shift+minus" = "launch --cwd=current --location=hsplit";
      "ctrl+shift+left" = "previous_tab";
      "ctrl+shift+right" = "next_tab";
      "ctrl+shift+w" = "close_window";

      "ctrl+shift+z" = "scroll_to_prompt -1";
      "ctrl+shift+x" = "scroll_to_prompt 1";
    };
  };
}
