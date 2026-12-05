{
  config,
  pkgs,
  lib,
  inputs,
  ...
}:

{
  imports = [
    ../../common
    (import ../../common/homelab-wireguard.nix "10.77.0.10")
    ../../users/viggokh
    ./hardware-configuration.nix
  ];

  minima = {
    enable = true;
    displays = {
      eDP-1 = {
        res = "2256x1504";
        position = {
          x = 0;
          y = 0;
        };
        scale = 1.6;
        workspace = 1;
        primary = true;
      };
      DP-3 = {
        res = "1920x1080";
        position = {
          x = -1920;
          y = 0;
        };
        scale = 1.0;
      };
    };
  };

  age = {
    identityPaths = [ "/home/viggokh/.ssh/id_ed25519" ];
  };

  users.groups.libvirtd.members = [ "viggokh" ];

  boot = {
    loader = {
      grub = {
        enable = true;
        device = "nodev";
        efiSupport = true;
        useOSProber = true;
      };
      efi.canTouchEfiVariables = true;
    };

    consoleLogLevel = 3;

    initrd = {
      verbose = false;
      systemd.enable = true;
    };

    kernelPackages = pkgs.linuxPackages_latest;

    kernelParams = [
      "quiet"
      "splash"
      "intremap=on"
      "boot.shell_on_fail"
      "udev.log_priority=3"
      "rd.systemd.show_status=auto"
      "zswap.enabled=1"
      "zswap.compressor=lz4"
      "zswap.max_pool_percent=20"
      "zswap.shrinker_enabled=1"
    ];

    plymouth = {
      enable = true;
      font = "${pkgs.hack-font}/share/fonts/truetype/Hack-Regular.ttf";
      logo = "${pkgs.nixos-icons}/share/icons/hicolor/128x128/apps/nix-snowflake.png";
    };
  };

  swapDevices = [
    {
      device = "/var/lib/swapfile";
      size = 16 * 1024;
    }
  ];

  hardware.steam-hardware.enable = true;

  programs.steam = {
    enable = true;
    extest.enable = true;
    # TODO: remove once on nixos-26.11 (or when the "nixos/steam: use 64-bit extest" fix
    # lands in nixos-26.05); our pinned 26.05 still preloads the 32-bit extest, which the
    # 64-bit Steam client (steamrt64) rejects, breaking Steam Input's joystick mouse.
    package = pkgs.steam.override (prev: {
      extraEnv = (prev.extraEnv or { }) // {
        LD_PRELOAD = "${pkgs.extest}/lib/libextest.so";
      };
    });
    extraPackages = with pkgs; [
      hidapi
    ];
  };

  programs.virt-manager.enable = true;

  virtualisation = {
    libvirtd.enable = true;
    spiceUSBRedirection.enable = true;
  };

  networking.hostName = "framework13";
  services.displayManager.ly.enable = true;

  services.sunshine = {
    enable = true;
    openFirewall = true;
    settings = {
      encoder = "vaapi";
    };
  };

  programs.obs-studio = {
    plugins = with pkgs.obs-studio-plugins; [
      obs-vaapi
    ];
  };

  services.xserver.videoDrivers = [ "amdgpu" ];
  hardware.bluetooth.enable = true;
  hardware.graphics = {
    enable = true;
    enable32Bit = true;
  };

  services.udev.packages = with pkgs; [
    platformio-core.udev
    openocd
    airtame
    geteduroam
  ];

  virtualisation.virtualbox.host.enable = true;
  virtualisation.virtualbox.host.enableExtensionPack = true;
  users.extraGroups.vboxusers.members = [ "viggokh" ];

  services.power-profiles-daemon.enable = true;

  console.keyMap = "dk-latin1";

  services.xserver.xkb.layout = "dk";

  services.ratbagd.enable = true;

  services.flatpak.packages = [
    "com.stremio.Stremio"
  ];

  environment.systemPackages = with pkgs; [
    gimp
    inkscape
    kicad
    protontricks
    steam-rom-manager
    piper
  ];
}
