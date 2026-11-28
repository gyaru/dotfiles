{
  inputs,
  self,
  ...
}: let
  withFlake = path: {pkgs, ...} @ args:
    import path (args
      // {
        inherit inputs pkgs;
        flake = self;
      });
in {
  flake.modules.nixos = {
    adguardhome = ./adguardhome.nix;
    amd-server-power = ./amd-server-power.nix;
    english-locale = ./english-locale.nix;
    external-gaming = ./external-gaming.nix;
    firewall = ./firewall.nix;
    flake-inputs = withFlake ./flake-inputs.nix;
    flatpak = ./flatpak.nix;
    kernel-hardening = ./kernel-hardening.nix;
    kodi-tv = withFlake ./kodi-tv.nix;
    nix = withFlake ./nix.nix;
    nix-builder = ./nix-builder.nix;
    nix-index = withFlake ./nix-index.nix;
    nvidia = ./nvidia.nix;
    prometheus-endpointslice = ./prometheus-endpointslice.nix;
    server-hardening = ./server-hardening.nix;
    shell = ./shell.nix;
    slop = withFlake ./slop.nix;
    ssh = ./ssh.nix;
    ssh-client = withFlake ./ssh-client.nix;
    stockholm-time = ./stockholm-time.nix;
    tailscale = ./tailscale.nix;
    virtual-machines = ./virtual-machines.nix;
    zfs = ./zfs.nix;
  };
}
