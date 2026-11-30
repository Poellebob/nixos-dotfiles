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

  services.searx = {
    enable = true;
    redisCreateLocally = true;
    environmentFile = config.age.secrets.searxng-secret.path;
    settings = {
      server = {
        bind_address = "127.0.0.1";
        port = 8888;
      };
      general = {
        debug = false;
        instance_name = "searx";
      };
      ui = {
        default_theme = "simple";
        theme_args.simple_style = "auto";
      };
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
