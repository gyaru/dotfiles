{inputs, ...}: {
  imports = [
    ./audio.nix
    ./base.nix
    ./desktop.nix
    ./bluetooth.nix
    ./file-manager.nix
    ./network-tuning.nix
    ./flatpak.nix
    ./gaming.nix
    ./security.nix
    ./kernel-hardening.nix
    ./wayland.nix
    ./nix-builder.nix
    inputs.hjem.nixosModules.default
    ./shell.nix
    ./fonts.nix
    ./desktop-locale.nix
    ./stockholm-time.nix
    ./firewall.nix
    ./tailscale.nix
    ./nix-index.nix
    ./onepassword.nix
  ];
}
