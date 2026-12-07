{
  description = "lis' nix flakes";

  nixConfig = {
    extra-experimental-features = ["pipe-operators"];
    extra-substituters = ["https://nixos-raspberrypi.cachix.org"];
    extra-trusted-public-keys = ["nixos-raspberrypi.cachix.org-1:4iMO9LXa8BqhU+Rpg6LQKiGa2lsNh/j2oiYLNOQ5sPI="];
  };

  outputs = {self, ...}: let
    pins = import ./.tack;
    inherit (pins.nixpkgs.lib.attrsets) removeAttrs;
    inherit (pins.nixpkgs.lib.filesystem) listFilesRecursive;
    inherit (pins.nixpkgs.lib.lists) filter;
    inherit (pins.nixpkgs.lib.strings) hasSuffix;

    inputs = removeAttrs pins ["__functor" "_meta" "_patched"];
  in
    inputs.flake-parts.lib.mkFlake {
      inputs = inputs // {self = self // {inherit inputs;};};
    } {
      imports = filter (hasSuffix ".mod.nix") (listFilesRecursive ./.);
    };
}
