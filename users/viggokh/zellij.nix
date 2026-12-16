{
  programs.zellij = {
    enable = true;
    settings = {
      theme = "catppuccin-mocha";
      show_startup_tips = false;
      show_release_notes = false;
      # Closing the terminal window should end the session instead of detaching.
      on_force_close = "quit";
      # Put tabs and mode information on one bottom line, like lualine.
      default_layout = "compact";
      ui.pane_frames = {
        border_style = "heavy";
        border_rounded_corners = false;
      };
    };

    extraConfig = ''
      keybinds preset="unlock-first" unlock="Ctrl Space" {
          normal {
              bind "h" { MoveFocus "Left"; SwitchToMode "Locked"; }
              bind "j" { MoveFocus "Down"; SwitchToMode "Locked"; }
              bind "k" { MoveFocus "Up"; SwitchToMode "Locked"; }
              bind "l" { MoveFocus "Right"; SwitchToMode "Locked"; }
              bind "|" { NewPane "Right"; SwitchToMode "Locked"; }
              bind "-" { NewPane "Down"; SwitchToMode "Locked"; }
              bind "c" { NewTab; SwitchToMode "Locked"; }
              bind "d" { Detach; }
              bind "[" { SwitchToMode "Scroll"; }
          }
      }
    '';
  };
}
