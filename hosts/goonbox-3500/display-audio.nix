{ pkgs, ... }:

let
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
in
{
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
}
