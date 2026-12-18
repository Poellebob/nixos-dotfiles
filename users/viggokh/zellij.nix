{ pkgs, ... }:

{
  programs.zellij = {
    enable = true;

    settings = {
      theme = "catppuccin-mocha";
      show_startup_tips = false;
      show_release_notes = false;
      mirror_resizes_source_pane = true;

      on_force_close = "quit";
      default_layout = "compact-top";

      ui.pane_frames = {
        border_style = "heavy";
        border_rounded_corners = false;
        hide_session_name = true;
      };
    };

    layouts.compact-top = /* kdl */ ''
      layout {
          default_tab_template {
              pane size=1 borderless=true {
                  plugin location="compact-bar"
              }
              children
          }
      }
    '';

    extraConfig = /* kdl */ ''
      terminal {
          padding 0
          padding_balance true
          padding_color "extend"
      }

      keybinds preset="unlock-first" unlock="Ctrl Space" {
          shared {
              bind "Alt h" { MoveFocus "Left"; }
              bind "Alt j" { MoveFocus "Down"; }
              bind "Alt k" { MoveFocus "Up"; }
              bind "Alt l" { MoveFocus "Right"; }
          }

          normal {
              bind "h" { MoveFocus "Left"; SwitchToMode "Locked"; }
              bind "j" { MoveFocus "Down"; SwitchToMode "Locked"; }
              bind "k" { MoveFocus "Up"; SwitchToMode "Locked"; }
              bind "l" { MoveFocus "Right"; SwitchToMode "Locked"; }

              bind "1" { GoToTab 1; SwitchToMode "Locked"; }
              bind "2" { GoToTab 2; SwitchToMode "Locked"; }
              bind "3" { GoToTab 3; SwitchToMode "Locked"; }
              bind "4" { GoToTab 4; SwitchToMode "Locked"; }
              bind "5" { GoToTab 5; SwitchToMode "Locked"; }
              bind "6" { GoToTab 6; SwitchToMode "Locked"; }
              bind "7" { GoToTab 7; SwitchToMode "Locked"; }
              bind "8" { GoToTab 8; SwitchToMode "Locked"; }
              bind "9" { GoToTab 9; SwitchToMode "Locked"; }
              bind "0" { GoToTab 10; SwitchToMode "Locked"; }

              bind "n" { GoToNextTab; SwitchToMode "Locked"; }
              bind "p" { GoToPreviousTab; SwitchToMode "Locked"; }

              bind "|" { NewPane "Right"; SwitchToMode "Locked"; }
              bind "-" { NewPane "Down"; SwitchToMode "Locked"; }
              bind "c" { NewTab; SwitchToMode "Locked"; }
              bind "d" { Detach; }
          }
      }

      plugins {
          compact-bar location="file:${pkgs.zjstatus}/bin/zjstatus.wasm" {
              format_left   "{mode}{tabs}#[fg=#313244,bg=#181825]"
              format_center ""
              format_right  "{swap_layout}"
              format_space  "#[bg=#181825]"

              border_enabled "false"
              hide_frame_for_single_pane "false"

              // Modes
              mode_locked  "#[fg=#1e1e2e,bg=#89b4fa,bold] LOCKED #[fg=#89b4fa,bg=#313244]"
              mode_normal  "#[fg=#1e1e2e,bg=#cba6f7,bold] NORMAL #[fg=#cba6f7,bg=#313244]"
              mode_resize  "#[fg=#1e1e2e,bg=#f9e2af,bold] RESIZE #[fg=#f9e2af,bg=#313244]"
              mode_pane    "#[fg=#1e1e2e,bg=#cba6f7,bold] PANE #[fg=#cba6f7,bg=#313244]"
              mode_tab     "#[fg=#1e1e2e,bg=#94e2d5,bold] TAB #[fg=#94e2d5,bg=#313244]"
              mode_scroll  "#[fg=#1e1e2e,bg=#fab387,bold] SCROLL #[fg=#fab387,bg=#313244]"
              mode_search  "#[fg=#1e1e2e,bg=#a6e3a1,bold] SEARCH #[fg=#a6e3a1,bg=#313244]"
              mode_session "#[fg=#1e1e2e,bg=#f5c2e7,bold] SESSION #[fg=#f5c2e7,bg=#313244]"
              mode_move    "#[fg=#1e1e2e,bg=#eba0ac,bold] MOVE #[fg=#eba0ac,bg=#313244]"

              // Tabs
              tab_normal    "#[fg=#cdd6f4,bg=#313244] {index}: {name} "
              tab_active    "#[fg=#89b4fa,bg=#313244,bold] {index}: {name} "
              tab_separator "#[fg=#9399b2,bg=#313244]"

              // Right section
              swap_layout_format "#[fg=#89b4fa,bg=#181825]#[fg=#1e1e2e,bg=#89b4fa,bold] {name} "
              swap_layout_hide_if_empty "true"
          }
      }
    '';
  };

  # Preserve the built-in compact swap layouts,
  # but move the status bar above the terminal panes.
  xdg.configFile."zellij/layouts/compact-top.swap.kdl".source =
    pkgs.runCommand "zellij-compact-top-swap.kdl"
      {
        nativeBuildInputs = [
          pkgs.zellij
          pkgs.python3
        ];
      }
      ''
        zellij setup --dump-swap-layout compact > original.kdl

        python3 - <<'PY'
        import os
        import re
        from pathlib import Path

        original = Path("original.kdl").read_text()

        result, count = re.subn(
            r'(?m)^([ \t]*)children[ \t]*\n'
            r'(\1pane[^\n]*\{\n'
            r'[ \t]*plugin location="(?:zellij:)?compact-bar"[ \t]*\n'
            r'\1\}[ \t]*\n)',
            r'\2\1children\n',
            original,
        )

        if count == 0:
            raise RuntimeError("Could not locate the compact-bar template")

        Path(os.environ["out"]).write_text(result)
        PY
      '';
}
