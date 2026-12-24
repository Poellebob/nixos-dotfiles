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
      default_layout = "barless";

      ui.pane_frames = {
        border_style = "heavy";
        border_rounded_corners = false;
        hide_session_name = true;
      };
    };

    layouts.barless = /* kdl */ ''
      layout {
          default_tab_template {
              children
          }

          tab_template name="ui" {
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
    '';
  };
}
