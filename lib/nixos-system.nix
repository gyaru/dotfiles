{
  inputs,
  self,
}: {
  hostName,
  module,
}: let
  inherit (inputs.nixpkgs.lib.modules) mkDefault;
  inherit (inputs.nixpkgs.lib) nixosSystem;
in
  nixosSystem {
    specialArgs = {
      inherit inputs;
      flake = self;
    };

    modules = [
      ../modules/nixos/nix.nix
      ../modules/nixos/flake-inputs.nix
      ../modules/nixos/ssh-client.nix
      {
        networking.hostName = mkDefault hostName;

        nixpkgs = {
          config.allowUnfree = true;
          overlays = [
            self.overlays.additions
            self.overlays.modifications
          ];
        };
      }
      module
    ];
  }
