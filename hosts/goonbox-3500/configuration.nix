{
  config,
  pkgs,
  lib,
  inputs,
  ...
}:

let
  wivrnpkg = pkgs.wivrn.override {
    cudaSupport = true;
  };

  displayAudioProfiles = pkgs.writeText "goonbox-display-audio.conf" ''
    [General]
    auto-profiles = no

    [Mapping hdmi-stereo]
    description = Digital Stereo (HDMI)
    device-strings = hdmi:%f
    paths-output = hdmi-output-0
    channel-map = left,right
    priority = 9
    direction = output

    [Mapping hdmi-stereo-extra1]
    description = Digital Stereo (HDMI 2)
    device-strings = hdmi:%f,1
    paths-output = hdmi-output-1
    channel-map = left,right
    priority = 7
    direction = output

    [Profile display-stereo]
    description = Samsung Monitor and LG TV
    output-mappings = hdmi-stereo hdmi-stereo-extra1
    priority = 6000
  '';

  vrrun = pkgs.writeShellScriptBin "vrrun" ''
    exec env \
      PRESSURE_VESSEL_FILESYSTEMS_RW="$XDG_RUNTIME_DIR/wivrn/comp_ipc" \
      PRESSURE_VESSEL_IMPORT_OPENXR_1_RUNTIMES=1 \
      QT_QPA_PLATFORM=xcb \
      "$@"
  '';
in
{
  imports = [
    ../../common
    (import ../../common/homelab-wireguard.nix "10.77.0.11")
    ../../users/viggokh
    ./hardware-configuration.nix
    inputs.home-manager.nixosModules.home-manager
  ];

  nixpkgs.overlays = [
    (final: prev: {
      wayvr = prev.symlinkJoin {
        name = "wayvr";
        paths = [ prev.wayvr ];
        nativeBuildInputs = [ prev.makeWrapper ];
        postBuild = ''
          wrapProgram $out/bin/wayvr \
            --run 'export PRESSURE_VESSEL_FILESYSTEMS_RW="$XDG_RUNTIME_DIR/wivrn/comp_ipc"' \
            --run 'export PRESSURE_VESSEL_IMPORT_OPENXR_1_RUNTIMES=1'
        '';
      };
    })
  ];

  age = {
    identityPaths = [ "/home/viggokh/.ssh/id_ed25519" ];
    secrets.goonbox-playit = {
      file = ../../secrets/goonbox-playit.age;
    };
  };

  minima = {
    enableNvidia = true;
    displays = {
      DP-1 = {
        res = "1920x1080";
        hz = 144;
        position = {
          x = 0;
          y = 0;
        };
        scale = 1.0;
        workspace = 1;
        primary = true;
      };
      DP-2 = {
        res = "2560x1440";
        hz = 60;
        position = {
          x = -1920;
          y = 0;
        };
        scale = 1.333333;
        workspace = 10;
      };
    };
  };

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

    kernelPackages = pkgs.cachyosKernels.linuxPackages-cachyos-bore;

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
      "nvidia-drm.fbdev=1"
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

  users.groups.libvirtd.members = [ "viggokh" ];
  users.extraGroups.docker.members = [ "viggokh" ];

  networking.hostName = "goonbox-3500";

  services.xserver.videoDrivers = [ "nvidia" ];
  hardware.nvidia = {
    open = true;
    modesetting.enable = true;
    nvidiaSettings = true;
  };
  hardware.graphics = {
    enable = true;
    enable32Bit = true;
    extraPackages = with pkgs; [
      cudaPackages.cudatoolkit
      nvidia-vaapi-driver
      libva
    ];
  };

  services.displayManager.ly.enable = true;

  hardware.bluetooth.enable = true;

  console.keyMap = "dk-latin1";

  services.xserver.xkb.layout = "dk";

  programs.virt-manager.enable = true;

  virtualisation = {
    libvirtd.enable = true;
    spiceUSBRedirection.enable = true;
    docker.enable = true;
  };

  virtualisation.virtualbox.host.enable = true;
  virtualisation.virtualbox.host.enableExtensionPack = true;
  users.extraGroups.vboxusers.members = [ "viggokh" ];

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
    remotePlay.openFirewall = true;

    gamescopeSession = {
      enable = false;
      args = [
        "--backend"
        "drm"
        "--prefer-output"
        "HDMI-A-1"
        "--output-width"
        "1920"
        "--output-height"
        "1080"
        "-r"
        "60"
      ];
      env = {
        LIBVA_DRIVER_NAME = "nvidia";
        NVD_BACKEND = "direct";
      };
    };
  };
  hardware.steam-hardware.enable = true;
  environment.sessionVariables.LIBVA_DRIVER_NAME = "nvidia";
  programs.gamescope = {
    enable = true;
    capSysNice = false;
  };

  programs.obs-studio = {
    package = (
      pkgs.obs-studio.override {
        cudaSupport = true;
      }
    );
  };

  specialisation.vr.configuration = {
    home-manager.users.viggokh = { config, pkgs, ... }: {
      xdg.configFile."openxr/1/active_runtime.json" = {
        source = "${wivrnpkg}/share/openxr/1/openxr_wivrn.json";
        force = true;
      };

      xdg.configFile."openvr/openvrpaths.vrpath" = {
        text = ''
          {
            "config" : [
              "${config.xdg.dataHome}/Steam/config"
            ],
            "external_drivers" : null,
            "jsonid" : "vrpathreg",
            "log" : [
              "${config.xdg.dataHome}/Steam/logs"
            ],
            "runtime" : [
              "${pkgs.xrizer}/lib/xrizer"
            ],
            "version" : 1
          }
        '';
        force = true;
      };
    };
  };

  services.wivrn = {
    enable = true;
    openFirewall = true;
    steam = {
      importOXRRuntimes = true;
      package = config.programs.steam.package;
    };
    autoStart = true;
    package = wivrnpkg;
  };

  services.sunshine = {
    enable = true;
    openFirewall = true;
    capSysAdmin = true;
    package = pkgs.sunshine.override {
      cudaSupport = true;
    };
    settings = {
      encoder = "nvenc";
    };
  };

  services.playit = {
    enable = true;
    secretPath = config.age.secrets.goonbox-playit.path;
  };

  fileSystems."/home/viggokh/storage" = {
    device = "/dev/nvme0n1p3";
    fsType = "ext4";
    options = [ "nofail" ];
  };

  services.ratbagd.enable = true;

  services.pipewire.wireplumber.extraConfig."60-display-audio" = {
    "monitor.alsa.rules" = [
      {
        matches = [ { "device.name" = "alsa_card.pci-0000_01_00.1"; } ];
        # Expose both display sinks without choosing a default output.
        actions.update-props = {
          "api.alsa.use-ucm" = false;
          "device.profile-set" = "${displayAudioProfiles}";
        };
      }
    ];
  };

  services.flatpak.packages = [
    "com.stremio.Stremio"
  ];

  # Stremio's WebKit UI renders blank on native Wayland on this host.
  services.flatpak.overrides.settings."com.stremio.Stremio".Context.sockets = [
    "x11"
    "!wayland"
  ];

  environment.systemPackages = with pkgs; [
    vrrun
    inputs.blender-cuda.packages.${pkgs.stdenv.hostPlatform.system}.blender-with-cuda
    wayvr
    shadps4
    libva
    libva-utils
    android-tools
    xrizer
    winboat
    docker-compose
    podman
    podman-compose
    freerdp
    dolphin-emu
    moonlight-qt
    gimp
    inkscape
    kicad
    protontricks
    steam-rom-manager
    piper
    qpwgraph
  ];
}
