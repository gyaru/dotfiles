{
  flake,
  pkgs,
  ...
}: {
  programs.nh.enable = true;

  programs.tack = {
    enable = true;
    package = flake.packages.${pkgs.stdenv.hostPlatform.system}.tack;
  };

  nix.channel.enable = false;

  nix.settings = {
    auto-optimise-store = true;
    experimental-features = ["nix-command" "flakes" "pipe-operators"];
  };
}
