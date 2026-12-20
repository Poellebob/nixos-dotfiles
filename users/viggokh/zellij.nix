{ pkgs, ... }:

{
  programs.zellij = {
    enable = true;
    package = pkgs.zellij.override {
      zellij-unwrapped = pkgs.zellij-unwrapped.overrideAttrs (old: {
        patches = (old.patches or [ ]) ++ [ ./zellij-horizontal-scroll.patch ];
      });
    };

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

          tab_template name="ui" {
              pane size=1 borderless=true {
                  plugin location="compact-bar"
              }
              children
          }

          swap_tiled_layout name="vertical" {
              ui max_panes=4 {
                  pane split_direction="vertical" {
                      pane
                      pane { children; }
                  }
              }
              ui max_panes=7 {
                  pane split_direction="vertical" {
                      pane { children; }
                      pane { pane; pane; pane; pane; }
                  }
              }
              ui max_panes=11 {
                  pane split_direction="vertical" {
                      pane { children; }
                      pane { pane; pane; pane; pane; }
                      pane { pane; pane; pane; pane; }
                  }
              }
          }

          swap_tiled_layout name="horizontal" {
              ui max_panes=3 {
                  pane
                  pane
              }
              ui max_panes=7 {
                  pane {
                      pane split_direction="vertical" { children; }
                      pane split_direction="vertical" { pane; pane; pane; }
                  }
              }
              ui max_panes=11 {
                  pane {
                      pane split_direction="vertical" { children; }
                      pane split_direction="vertical" { pane; pane; pane; }
                      pane split_direction="vertical" { pane; pane; pane; }
                  }
              }
          }

          swap_tiled_layout name="stacked" {
              ui min_panes=3 {
                  pane stacked=true { children; }
              }
          }

          swap_tiled_layout name="half-stacked" {
              ui min_panes=4 {
                  pane split_direction="vertical" {
                      pane
                      pane stacked=true { children; }
                  }
              }
          }

          swap_floating_layout name="staggered" {
              floating_panes
          }

          swap_floating_layout name="enlarged" {
              floating_panes max_panes=10 {
                  pane { x "5%"; y 1; width "90%"; height "90%"; }
                  pane { x "5%"; y 2; width "90%"; height "90%"; }
                  pane { x "5%"; y 3; width "90%"; height "90%"; }
                  pane { x "5%"; y 4; width "90%"; height "90%"; }
                  pane { x "5%"; y 5; width "90%"; height "90%"; }
                  pane { x "5%"; y 6; width "90%"; height "90%"; }
                  pane { x "5%"; y 7; width "90%"; height "90%"; }
                  pane { x "5%"; y 8; width "90%"; height "90%"; }
                  pane { x "5%"; y 9; width "90%"; height "90%"; }
                  pane { x 10; y 10; width "90%"; height "90%"; }
              }
          }

          swap_floating_layout name="spread" {
              floating_panes max_panes=1 {
                  pane { y "50%"; x "50%"; }
              }
              floating_panes max_panes=2 {
                  pane { x "1%"; y "25%"; width "45%"; }
                  pane { x "50%"; y "25%"; width "45%"; }
              }
              floating_panes max_panes=3 {
                  pane { y "55%"; width "45%"; height "45%"; }
                  pane { x "1%"; y "1%"; width "45%"; }
                  pane { x "50%"; y "1%"; width "45%"; }
              }
              floating_panes max_panes=4 {
                  pane { x "1%"; y "55%"; width "45%"; }
                  pane { x "50%"; y "55%"; width "45%"; }
                  pane { x "1%"; y "1%"; width "45%"; }
                  pane { x "50%"; y "1%"; width "45%"; }
              }
          }
      }
    '';

    extraConfig = /* kdl */ ''
      terminal {
          hide_session_name true
          border_style "single"
          border_rounded_corners true
      }

      keybinds preset="unlock-first" unlock="Ctrl Space" {
          shared {
              bind "Alt h" { MoveFocus "Left"; }
              bind "Alt j" { MoveFocus "Down"; }
              bind "Alt k" { MoveFocus "Up"; }
              bind "Alt l" { MoveFocus "Right"; }

              bind "Alt 1" { GoToTab 1; }
              bind "Alt 2" { GoToTab 2; }
              bind "Alt 3" { GoToTab 3; }
              bind "Alt 4" { GoToTab 4; }
              bind "Alt 5" { GoToTab 5; }
              bind "Alt 6" { GoToTab 6; }
              bind "Alt 7" { GoToTab 7; }
              bind "Alt 8" { GoToTab 8; }
              bind "Alt 9" { GoToTab 9; }
              bind "Alt 0" { GoToTab 10; }
          }

          normal {
              bind "h" { MoveFocus "Left"; SwitchToMode "Locked"; }
              bind "j" { MoveFocus "Down"; SwitchToMode "Locked"; }
              bind "k" { MoveFocus "Up"; SwitchToMode "Locked"; }
              bind "l" { MoveFocus "Right"; SwitchToMode "Locked"; }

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
}
