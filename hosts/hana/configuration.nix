{
  config,
  flake,
  inputs,
  lib,
  pkgs,
  ...
}: let
  inherit (lib.modules) mkDefault mkForce;
  inherit (lib.lists) singleton;
  rpiPackages = inputs.nixos-raspberrypi.packages.${pkgs.stdenv.hostPlatform.system};
in {
  imports = [
    inputs.agenix.nixosModules.default
    inputs.nixos-hardware.nixosModules.raspberry-pi-4
    inputs.nixos-raspberrypi.nixosModules.trusted-nix-caches
    flake.modules.nixos.base
    flake.modules.nixos.ssh
    flake.modules.nixos.stockholm-time
  ];

  age.secrets.hana-wifi-password = {
    file = ../../secrets/hana-wifi-password.age;
    mode = "0400";
    owner = "root";
    group = "root";
  };

  boot.kernelPackages = rpiPackages.linuxPackages_rpi4;

  boot.initrd.availableKernelModules = [
    "uas"
    "usb_storage"
    "xhci_pci"
  ];
  boot.loader = {
    efi = {
      canTouchEfiVariables = false;
      efiSysMountPoint = "/boot";
    };
    generic-extlinux-compatible.enable = mkForce false;
    grub = {
      enable = true;
      device = "nodev";
      efiInstallAsRemovable = true;
      efiSupport = true;
    };
  };

  environment.systemPackages = [
    pkgs.alsa-utils
    pkgs.git
    pkgs.htop
    pkgs.usbutils
  ];

  fileSystems."/" = {
    device = "/dev/disk/by-label/HANA_ROOT";
    fsType = "ext4";
    options = singleton "noatime";
  };
  fileSystems."/boot" = {
    device = "/dev/disk/by-label/HANA_FW";
    fsType = "vfat";
    options = [
      "dmask=0022"
      "fmask=0022"
    ];
  };

  hardware = {
    deviceTree.enable = true;

    enableRedistributableFirmware = true;
    raspberry-pi.firmware = {
      enable = true;
      package = rpiPackages.raspberrypifw;
      path = "/boot";
      uboot.enable = true;
    };
  };

  networking.networkmanager = {
    enable = true;
    ensureProfiles = {
      profiles.mimi = {
        connection = {
          autoconnect = true;
          id = "mimi";
          interface-name = "wlan0";
          type = "wifi";
          uuid = "76099f93-6f07-423d-9a91-4c118cc1d11a";
        };
        wifi = {
          mode = "infrastructure";
          ssid = "mimi";
        };
        wifi-security = {
          auth-alg = "open";
          key-mgmt = "wpa-psk";
          psk-flags = 1;
        };
        ipv4.method = "auto";
        ipv6 = {
          addr-gen-mode = "stable-privacy";
          method = "auto";
        };
      };
      secrets.entries = singleton {
        matchId = "mimi";
        matchSetting = "802-11-wireless-security";
        key = "psk";
        file = config.age.secrets.hana-wifi-password.path;
      };
    };
  };

  nix.settings.trusted-users = singleton "lis";

  nixpkgs.hostPlatform = mkDefault "aarch64-linux";

  security.sudo.wheelNeedsPassword = false;

  services.pipewire = {
    enable = true;
    alsa.enable = true;
    pulse.enable = true;
  };

  users.users.lis = {
    isNormalUser = true;
    extraGroups = [
      "audio"
      "input"
      "networkmanager"
      "render"
      "video"
      "wheel"
    ];
    openssh.authorizedKeys.keys = flake.people.lis.sshKeys;
  };

  system.boot.loader.kernelFile = "Image";

  system.stateVersion = "26.05";
}
