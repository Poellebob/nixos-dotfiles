{
  config,
  pkgs,
  lib,
  ...
}:

{
  imports = [
    ./common.nix
  ];

  age.secrets = {
    searxng-secret = {
      file = ../../secrets/searxng.age;
      owner = "searx";
    };
    cemu-keys = {
      file = ../../secrets/cemu-keys.age;
      owner = "viggokh";
    };
  };

  services.flatpak.packages = [
    "com.stremio.Stremio"
  ];

  # Stremio's WebKit UI renders blank on native Wayland on this host.
  services.flatpak.overrides.settings."com.stremio.Stremio" = {
    Context.sockets = [ "wayland" ];
    Environment = {
      GDK_BACKEND = "wayland";
    };
  };

  users.users.viggokh.packages = with pkgs; [
    cemu
    ryubing
    tor-browser
    prismlauncher
    vesktop
    spotify
  ];

  home-manager.users.viggokh =
    {
      config,
      pkgs,
      nixosConfig,
      ...
    }:
    {
      home.file.".config/Cemu/keys.txt".source =
        config.lib.file.mkOutOfStoreSymlink nixosConfig.age.secrets.cemu-keys.path;

      minima = {
        autostart = lib.optional nixosConfig.programs.steam.enable "steam -silent" ++ [
          "${pkgs.spotify}/bin/spotify --disable-gpu"
          "${pkgs.vesktop}/bin/vesktop --disable-gpu"
        ];

        specialWorkspaces = {
          discord = {
            keybind = [
              "Main"
              "m"
            ];
            rule = {
              app_id = [
                "discord"
                "vesktop"
              ];
              class = [
                "discord"
                "vesktop"
              ];
            };
          };
          spotify = {
            keybind = [
              "Main"
              "s"
            ];
            rule.class = [ "Spotify" ];
          };
        };
      };
    };
}
