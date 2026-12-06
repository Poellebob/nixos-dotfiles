# My nixos configuration

## Shell and editor

`users/viggokh/` owns the Zsh, Kitty, and Nixvim settings. WSL uses the same
shell and editor without Kitty or Minima. On desktop hosts, Super+Enter still
launches Kitty through Minima.

## Homelab WireGuard

`framework13` (`10.77.0.10`) and `goonbox-3500` (`10.77.0.11`) start
`wg0` automatically. On first activation NixOS generates a key at
`/var/lib/wireguard/homelab.key` if it is missing, and reuses it on future boots.
The root-owned directory is `0700` and the generated private key is `0600`.

On the Framework only, migrate the existing enrolled key **before the first
rebuild** so it keeps the same public key:

```sh
sudo install -d -o root -g root -m 0700 /var/lib/wireguard
sudo test ! -e /var/lib/wireguard/homelab.key &&
  sudo install -o root -g root -m 0600 \
    "$HOME/.local/state/homelab-wireguard.key" /var/lib/wireguard/homelab.key
```

If the destination already exists, check which public key it corresponds to
before proceeding; do not overwrite it blindly. After confirming the Framework
still uses its enrolled public key, remove the old user-owned copy.

Run the rebuild on each device, selecting its own flake output. The explicit
`path:` includes the shared module even before it is tracked by Git:

```sh
sudo nixos-rebuild switch --flake "path:$HOME/nixos-dotfiles#$(hostname)"
sudo wg show wg0 public-key
```

The last command prints only the public key. Enter it under the matching device
in the homelab repo's `networking/wireguard-public-keys.nix`
(`adminPeers.goonbox.publicKey` for `goonbox-3500`), then deploy the hive updates.
The interface can start before enrollment, but the hub will not accept it yet.

## equibop thebes
/home/viggokh/.config/equibop/settings/settings.json
https://github.com/refact0r/midnight-discord/blob/d16c0dd0b403bc0508a22b7ba2048a669a9887ce/themes/midnight.theme.css
```json
{
    "enabledThemes": [
        "midnight.theme.css"
    ],
}
```
