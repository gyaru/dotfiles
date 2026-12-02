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
  flake.modules.hjem = {
    "battle.net" = ./battle.net.nix;
    browser = ./browser.nix;
    desktop-apps = ./desktop-apps.nix;
    development = ./development.nix;
    git = withFlake ./git.nix;
    home = ./home.nix;
    hyprland = ./hyprland.nix;
    kitty = ./kitty.nix;
    niri = withFlake ./niri.nix;
    noctalia = withFlake ./noctalia.nix;
    obsidian = ./obsidian.nix;
    onepassword = ./onepassword.nix;
    shell = ./shell.nix;
    slop = withFlake ./slop.nix;
    xdg-user-dirs = ./xdg-user-dirs.nix;
    yubikey = withFlake ./yubikey.nix;
  };
}
