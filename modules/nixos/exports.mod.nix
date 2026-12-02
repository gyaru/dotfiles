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
    amd = ./amd.nix;
    amd-server-power = ./amd-server-power.nix;
    audio = ./audio.nix;
    base = ./base.nix;
    bluetooth = ./bluetooth.nix;
    desktop = ./desktop.nix;
    desktop-locale = ./desktop-locale.nix;
    english-locale = ./english-locale.nix;
    external-gaming = ./external-gaming.nix;
    file-manager = ./file-manager.nix;
    firewall = ./firewall.nix;
    flake-inputs = withFlake ./flake-inputs.nix;
    flatpak = ./flatpak.nix;
    fonts = ./fonts.nix;
    gaming = withFlake ./gaming.nix;
    home = inputs.hjem.nixosModules.default;
    kernel-hardening = ./kernel-hardening.nix;
    kodi-tv = withFlake ./kodi-tv.nix;
    network-tuning = ./network-tuning.nix;
    nix = withFlake ./nix.nix;
    nix-builder = ./nix-builder.nix;
    nix-index = withFlake ./nix-index.nix;
    nvidia = ./nvidia.nix;
    onepassword = ./onepassword.nix;
    prometheus-endpointslice = ./prometheus-endpointslice.nix;
    security = ./security.nix;
    server-hardening = ./server-hardening.nix;
    shell = ./shell.nix;
    slop = withFlake ./slop.nix;
    smb-mounts = withFlake ./smb-mounts.nix;
    ssh = ./ssh.nix;
    ssh-client = withFlake ./ssh-client.nix;
    stockholm-time = ./stockholm-time.nix;
    tailscale = ./tailscale.nix;
    virtual-machines = ./virtual-machines.nix;
    wayland = ./wayland.nix;
    yubikey = ./yubikey.nix;
    zfs = ./zfs.nix;
  };
}
