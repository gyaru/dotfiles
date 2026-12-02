{
  lib,
  osConfig,
  ...
}: let
  inherit (lib.meta) getExe';
  inherit (lib.modules) mkForce;
in {
  imports = [
    ../../../modules/hjem/workstation.nix
    ../../../modules/hjem/battle.net.nix
    ../../../modules/hjem/hyprland.nix
    ../../../modules/hjem/yubikey.nix
  ];

  enable = true;
  user = "lis";
  directory = "/home/lis";

  rum.desktops.niri.enable = mkForce false;

  rum.programs.zsh.loginConfig =
    mkForce
    /*
    zsh
    */
    ''
      if [[ -z "$WAYLAND_DISPLAY" && -z "$DISPLAY" && "$TTY" == /dev/tty1 ]]; then
        exec ${getExe' osConfig.programs.hyprland.package "start-hyprland"}
      fi
    '';
}
