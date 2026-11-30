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
    ];
    config = {
      permittedInsecurePackages = [
        "electron-40.10.5"
      ];
    };
  };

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
      thunderbird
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
        pkgs,
        ...
      }:
      {
        home.stateVersion = "26.05";
        imports = [
          minima.homeModules.default
          ./librewolf.nix
          ./tmux.nix
        ];

        home.sessionVariables = {
          EDITOR = "nvim";
        };
        home.shellAliases = {
          oc = "opencode";
        };

        xdg.mimeApps.defaultApplications = { };

        programs.opencode = {
          enable = true;
          agents = {
            chat = ./opencode/chat.md;
          };
        };

        minima = {
          enable = true;

          shell.enable = true;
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
          '';
        };
      };
  };
}
