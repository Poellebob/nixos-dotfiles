address:
{
  networking.wireguard.useNetworkd = false;
  networking.wireguard.interfaces.wg0 = {
    ips = [ "${address}/32" ];
    privateKeyFile = "/var/lib/wireguard/homelab.key";
    generatePrivateKeyFile = true;
    peers = [
      {
        publicKey = "nstVx75msbpVfpMK+TLNeX25Rd9BoZW32I3ejC7krFY=";
        endpoint = "193.181.217.212:51820";
        allowedIPs = [ "10.77.0.1/32" "10.77.0.2/32" "10.77.0.3/32" ];
        persistentKeepalive = 25;
      }
    ];
  };

  systemd.services.wireguard-wg0-key.serviceConfig = {
    StateDirectory = "wireguard";
    StateDirectoryMode = "0700";
  };
}
