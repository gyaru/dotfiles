{
  config,
  flake,
  inputs,
  lib,
  pkgs,
  ...
}: let
  inherit (lib.modules) mkDefault;
  inherit (lib.lists) singleton;
  tailscaleAddress = "100.88.168.16";
  waitForTailscale = lib.mkBefore ''
    for attempt in {1..30}; do
      if ${pkgs.iproute2}/bin/ip -4 -o addr show dev ${lib.escapeShellArg config.services.tailscale.interfaceName} to ${tailscaleAddress}/32 2>/dev/null | ${pkgs.gnugrep}/bin/grep -q .; then
        break
      fi
      if (( attempt == 30 )); then
        echo "Timed out waiting for Tailscale address ${tailscaleAddress}" >&2
        exit 1
      fi
      sleep 1
    done
  '';
in {
  imports = [
    inputs.agenix.nixosModules.default
    ./services/k3s.nix
    ./services/bunny-plus.nix
    ./services/grafana/default.nix
    ./zfs.nix
    ./services/samba.nix
    # ./services/wifi-ap.nix
    # ./services/router.nix
    ./services/network.nix

    ../../modules/nixos/nix-builder.nix
    ../../modules/nixos/kernel-hardening.nix
    ../../modules/nixos/server-hardening.nix
    ../../modules/nixos/amd-server-power.nix
    ../../modules/nixos/ssh.nix
    ../../modules/nixos/tailscale.nix
    ../../modules/nixos/adguardhome.nix
    ../../modules/nixos/firewall.nix
    ../../modules/nixos/english-locale.nix
    ../../modules/nixos/external-gaming.nix
    ../../modules/nixos/kodi-tv.nix
    ../../modules/nixos/nix-index.nix
    ../../modules/nixos/shell.nix
    ../../modules/nixos/slop.nix
    ../../modules/nixos/stockholm-time.nix
    ../../modules/nixos/zfs.nix
    ../../modules/nixos/virtual-machines.nix
  ];

  boot = {
    initrd = {
      availableKernelModules = [
        "nvme"
        "xhci_pci"
        "ahci"
        "usbhid"
        "usb_storage"
        "sd_mod"
      ];
      kernelModules = [
        "amdgpu"
        "drivetemp"
      ];
    };
    kernelModules = [
      "kvm-amd"
      "nct6775"
      "ntsync"
    ];
    extraModulePackages = [];

    loader = {
      systemd-boot = {
        enable = true;
        configurationLimit = 10;
      };
      efi.canTouchEfiVariables = true;
    };

    kernelParams = [
      "amd_iommu=on"
      "iommu=pt"
      "ahci.mobile_lpm_policy=3"
      "split_lock_detect=off"
    ];

    blacklistedKernelModules = singleton "nouveau";
    kernelPackages = pkgs.linuxKernel.packages.linux_xanmod;
  };

  fileSystems."/" = {
    device = "/dev/disk/by-uuid/6fc670fd-404d-40b0-ae11-9f2352a23271";
    fsType = "ext4";
  };

  fileSystems."/boot" = {
    device = "/dev/disk/by-uuid/C629-83F6";
    fsType = "vfat";
    options = [
      "fmask=0077"
      "dmask=0077"
    ];
  };

  swapDevices = [];

  hardware = {
    enableRedistributableFirmware = true;
    cpu.amd.updateMicrocode = mkDefault config.hardware.enableRedistributableFirmware;
  };

  services = {
    openssh = {
      openFirewall = false;
      settings = {
        KbdInteractiveAuthentication = false;
      };
    };
    journald.settings.Journal = {
      SystemMaxUse = "2G";
      RuntimeMaxUse = "256M";
    };
    avahi.enable = false;
    fstrim.enable = true;
  };

  nixpkgs = {
    hostPlatform = mkDefault "x86_64-linux";
  };

  zramSwap = {
    enable = true;
    memoryPercent = 50;
  };

  programs = {
    nix-ld.enable = true;
    git.enable = true;
  };

  networking = {
    hostName = "lapi";
    networkmanager.enable = false;
    useDHCP = false;
    defaultGateway = "192.168.1.1";
    interfaces.enp5s0.ipv4.addresses = singleton {
      address = "192.168.1.240";
      prefixLength = 24;
    };
    nameservers = [
      "192.168.1.240"
      "1.1.1.1"
      "1.0.0.1"
    ];
  };

  age.secrets.k3s-token = {
    file = ../../secrets/k3s-token.age;
    mode = "0400";
    owner = "root";
    group = "root";
  };

  security.sudo.extraRules = singleton {
    users = singleton "lis";
    commands = singleton {
      command = "ALL";
      options = singleton "NOPASSWD";
    };
  };

  users = {
    mutableUsers = true;
    users = {
      root.openssh.authorizedKeys.keys = flake.adminSshKeys;
      lis = {
        isNormalUser = true;
        shell = pkgs.zsh;
        group = "users";
        extraGroups = [
          "wheel"
          "kvm"
          "usbpassthrough"
          "libvirtd"
        ];
        openssh.authorizedKeys.keys = flake.people.lis.sshKeys;
      };
      mikan = {
        isNormalUser = true;
        shell = pkgs.zsh;
        group = "users";
        extraGroups = [
          "wheel"
          "kvm"
          "usbpassthrough"
        ];
        openssh.authorizedKeys.keys = flake.people.mikan.sshKeys;
      };
    };
  };

  systemd = {
    oomd.enableUserSlices = true;

    tmpfiles.rules = [
      "z /root/.ssh/authorized_keys 0600 root root -"
      "z /home/lis/.ssh/authorized_keys 0600 lis users -"
      "z /home/mikan/.ssh/authorized_keys 0600 mikan users -"
    ];

    targets = {
      sleep.enable = false;
      suspend.enable = false;
      hibernate.enable = false;
      hybrid-sleep.enable = false;
    };
  };

  environment.systemPackages = with pkgs; [
    pciutils
    lm_sensors
    fanctl
    ntfs3g
    kubernetes-helm
    smartmontools
    ripgrep
    jq
    atool
    unrar
    tmux
  ];

  systemd.services.adguardhome.preStart = waitForTailscale;
  systemd.services.slop = {
    wants = singleton "tailscaled.service";
    after = singleton "tailscaled.service";
    preStart = waitForTailscale;
  };

  modules.slop.server = {
    enable = true;
    host = tailscaleAddress;
    openFirewall = true;
    interfaces = singleton config.services.tailscale.interfaceName;
  };

  services.kodi-tv = {
    device = "/dev/dri/by-path/pci-0000:11:00.0-card";
    renderDevice = "/dev/dri/by-path/pci-0000:11:00.0-render";
    connector = "HDMI-A-1";
    audioDevice = "ALSA:hdmi:CARD=Generic,DEV=0";
    audioCard = "alsa_card.pci-0000_11_00.1";
    passwordFile = "/var/lib/kodi-tv-secrets/remote-password";
  };

  system.stateVersion = "25.11";
}
