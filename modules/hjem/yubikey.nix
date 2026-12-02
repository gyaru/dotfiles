{
  inputs,
  pkgs,
  ...
}: {
  packages = [
    inputs.agenix.packages.${pkgs.stdenv.hostPlatform.system}.default
    pkgs.age
    pkgs.age-plugin-yubikey
    pkgs.yubikey-manager
    pkgs.pam_u2f
  ];
}
