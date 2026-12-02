{pkgs, ...}: {
  packages = with pkgs; [
    gpu-screen-recorder
    imv
    kooha
    mpv
    obs-studio
    spotify
    telegram-desktop
    vesktop
  ];
}
