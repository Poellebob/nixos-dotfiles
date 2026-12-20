address:
{ inputs, ... }:
{
  networking.wireguard.useNetworkd = false;
  networking.wireguard.interfaces.wg0 = {
    ips = [ "${address}/32" ];
    privateKeyFile = "/var/lib/wireguard/homelab.key";
    generatePrivateKeyFile = true;
    peers = [ inputs.homelab.clientConfig.wireguard.peer ];
  };

  systemd.services.wireguard-wg0-key.serviceConfig = {
    StateDirectory = "wireguard";
    StateDirectoryMode = "0700";
  };
}
