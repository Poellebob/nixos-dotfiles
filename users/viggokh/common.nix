{
  config,
  pkgs,
  minima,
  inputs,
  ...
}:

{
  imports = [
    inputs.home-manager.nixosModules.home-manager
  ];

  nixpkgs = {
    overlays = [
      (final: prev: {
        qutebrowser = prev.qutebrowser.override { enableWideVine = true; };
      })
      (import ../../overlays/keyguard.nix)
    ];
    config = {
      permittedInsecurePackages = [
        "electron-40.10.5"
      ];
    };
  };

  # polkit loads Keyguard's unlock action from the system profile, not the user profile.
  environment.systemPackages = [ pkgs.keyguard ];

  # KConfig reads these defaults underneath Dolphin's writable user config.
  # Keep the menu bar hidden with immutable entries.
  environment.etc."xdg/dolphinrc".text = ''
    MenuBar[$i]=Disabled

    [CompactMode]
    PreviewSize=22

    [DetailsMode]
    PreviewSize=22
    RightPadding=0

    [General]
    GlobalViewProps=false

    [KFileDialog Settings]
    Places Icons Auto-resize=false
    Places Icons Static Size=22

    [MainWindow]
    MenuBar[$i]=Disabled

    [VersionControl]
    enabledPlugins=Git
  '';

  programs.zsh.enable = true;

  nix.settings.trusted-users = [ "viggokh" ];

  users.users.viggokh = {
    isNormalUser = true;
    description = "Viggo Kirkegaard Helstrup";
    extraGroups = [
      "libvirtd"
      "networkmanager"
      "wheel"
      "uucp"
      "dialout"
    ];
    shell = pkgs.zsh;

    packages = with pkgs; [
      neovide
      vscodium
      zed-editor
      obsidian
      ungoogled-chromium
      proton-vpn
      qbittorrent
    ];
  };

  home-manager = {
    useUserPackages = true;
    useGlobalPkgs = true;
    backupFileExtension = "bak";
    overwriteBackup = true;
    extraSpecialArgs = {
      inherit minima inputs;
      nixosConfig = config;
    };
    users.viggokh =
      {
        config,
        lib,
        pkgs,
        ...
      }:
      {
        home.stateVersion = "26.05";
        imports = [
          minima.homeModules.default
          inputs.nixvim.homeModules.nixvim
          ./nixvim
          ./shell.nix
          ./terminal.nix
          ./librewolf.nix
          ./thunderbird.nix
          ./zellij.nix
          ./mime.nix
        ];

        programs.zsh.shellAliases.lock = "qs -c ${lib.escapeShellArg config.minima.quickshellConfigName} ipc call minimaLock open";
        xdg.configFile.kdeglobals.text = lib.mkAfter ''
          [General]
          TerminalApplication=zellij terminal
          TerminalService=dev.zellij.Zellij.desktop
        '';
        # Dolphin stores its default view in an xattr on this directory.
        # Remove the old link before Home Manager can prune the now-empty directory.
        home.activation.preserveDolphinDefaultView = lib.hm.dag.entryBetween [ "linkGeneration" ] [ "writeBoundary" ] ''
          dolphinViewFile=${lib.escapeShellArg "${config.xdg.dataHome}/dolphin/view_properties/global/.directory"}
          if [[ "$(readlink -- "$dolphinViewFile")" == ${lib.escapeShellArg builtins.storeDir}/*-home-manager-files/* ]]; then
            run rm -- "$dolphinViewFile"
          fi
        '';
        home.shellAliases = {
          oc = "opencode";
        };

        programs.opencode = {
          enable = true;
          mutableSettings = true;
          cli = {
            diffs.source = "turn";
            tabs.mode = "off";
            keybinds."agent.cycle" = [
              "tab"
              "shift+tab"
            ];
            session = {
              grouping = "none";
              permissions = "prompt";
              verbosity = "high";
            };
            mini = {
              tools = "show";
              shell_output = "show";
            };
          };
          agents = {
            chat = ./opencode/chat.md;
          };
        };

        minima = {
          enable = true;
          terminal.command = "${lib.getExe config.programs.zellij.finalPackage} terminal";

          theming.enable = true;

          darkTheme = true;
          wallpaper.engineEnabled = true;
          panel.alwaysVisible = true;

          autostart = [
            "${pkgs.kdePackages.kdeconnect-kde}/bin/kdeconnectd"
          ];

          keybinds.layout.toggleSplit = [ ];

          hyprland.extraLua = /* lua */ ''
            hl.window_rule({
              match = {
                class = "steam_app_1245620"
              },
              render_unfocused = true
            })

            local bwLiteWidth, bwLiteHeight = 384, 260
            -- BW Lite can request a smaller height after drawing its contents.
            hl.window_rule({
              match = {
                class = "librewolf",
                title = [[^Extension: \(BW Lite\) - BW Lite.*$]],
              },
              min_size = "1 " .. bwLiteHeight,
            })

            -- LibreWolf can set the extension title after the popup is mapped.
            local function floatBwLite(w)
              if not w or not w.mapped or w.class ~= "librewolf"
                or not w.title or w.title:find("Extension: (BW Lite) - BW Lite", 1, true) ~= 1 then
                return
              end

              local fullscreen = w.fullscreen ~= 0 or w.fullscreen_client ~= 0
              local reset = fullscreen or not w.floating
              local resize = reset or w.size.x > bwLiteWidth or w.size.y < bwLiteHeight
              local height = reset and bwLiteHeight or math.max(w.size.y, bwLiteHeight)
              if fullscreen then
                hl.dispatch(hl.dsp.window.fullscreen_state({ window = w, internal = 0, client = 0 }))
              end
              if not w.floating then
                hl.dispatch(hl.dsp.window.float({ window = w, action = "set" }))
              end
              if resize then
                hl.dispatch(hl.dsp.window.resize({ window = w, x = bwLiteWidth, y = height }))
                hl.dispatch(hl.dsp.window.center({ window = w }))
              end
            end

            hl.on("window.open", floatBwLite)
            hl.on("window.title", floatBwLite)
            hl.on("window.fullscreen", function(w)
              if w and w.class == "librewolf" and (w.fullscreen ~= 0 or w.fullscreen_client ~= 0) then
                -- Let Hyprland finish applying the maximize request before undoing it.
                hl.timer(function() floatBwLite(w) end, { timeout = 1, type = "oneshot" })
              end
            end)
          '';
        };
      };
  };
}
