# Edit this configuration file to define what should be installed on
# your system.  Help is available in the configuration.nix(5) man page
# and in the NixOS manual (accessible by running ‘nixos-help’).

{
  config,
  pkgs,
  inputs,
  ...
}:

{
  nixpkgs.overlays = [ inputs.rocksmith-nix.overlays.default ];

  imports = [
    # Include the results of the hardware scan.
    ./hardware-configuration.nix
    ../../modules/packages.nix
    ../../modules/services.nix
    ../../modules/nvidia.nix
    ../../modules/hyprland.nix
    ../../modules/pipewire.nix
    ../../modules/bluetooth.nix
    #../../modules/gdm.nix
    ../../modules/greetd.nix
    ../../modules/chromium.nix
    ../../modules/appimage.nix
    ../../modules/nix-ld.nix
    ./exclusive-modules/syncthing.nix
  ];

  # Bootloader.
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  boot.kernelModules = [ "i2c-dev" ];
  boot.supportedFilesystems = [ "ntfs" ];

  networking.hostName = "rade"; # Define your hostname.
  # networking.wireless.enable = true;  # Enables wireless support via wpa_supplicant.

  # Configure network proxy if necessary
  # networking.proxy.default = "http://user:password@proxy:port/";
  # networking.proxy.noProxy = "127.0.0.1,localhost,internal.domain";

  # Enable networking
  networking.networkmanager.enable = true;
  networking.networkmanager.plugins = [ pkgs.networkmanager-openvpn ];

  # Set your time zone.
  time.timeZone = "Europe/Berlin";

  # Select internationalisation properties.
  i18n.defaultLocale = "en_US.UTF-8";

  i18n.extraLocaleSettings = {
    LC_ADDRESS = "de_DE.UTF-8";
    LC_IDENTIFICATION = "de_DE.UTF-8";
    LC_MEASUREMENT = "de_DE.UTF-8";
    LC_MONETARY = "de_DE.UTF-8";
    LC_NAME = "de_DE.UTF-8";
    LC_NUMERIC = "de_DE.UTF-8";
    LC_PAPER = "de_DE.UTF-8";
    LC_TELEPHONE = "de_DE.UTF-8";
    LC_TIME = "de_DE.UTF-8";
  };

  # Configure keymap in X11
  services.xserver.xkb = {
    layout = "us";
    variant = "";
  };

  # Define a user account. Don't forget to set a password with ‘passwd’.
  users.users.raphael = {
    isNormalUser = true;
    description = "Raphael Neubert";
    extraGroups = [
      "networkmanager"
      "wheel"
      "audio"
      "jackaudio"
      "i2c"
      "dialout"
    ];
    packages = with pkgs; [ ];
  };

  security.sudo.wheelNeedsPassword = false;

  # Allow unfree packages
  nixpkgs.config.allowUnfree = true;

  # List packages installed in system profile. To search, run:
  # $ nix search wget
  environment.systemPackages = with pkgs; [
    ardour
    # OpenJDK 25 currently uses an older glibc loader incompatible with OpenAL.
    (prismlauncher.override {
      jdk25 = temurin-bin-25;
      # SDL needs XInput2 for relative mouse capture under XWayland.
      additionalLibs = [ libxi ];
    })
    ddcutil
    qpwgraph
    piper # to configure logitech mouse, requires ratbagd service
  ];
  programs.steam.enable = true;

  services.ratbagd.enable = true; # for piper (logitech mouse)

  fonts.packages = with pkgs; [
    font-awesome
  ];

  # Some programs need SUID wrappers, can be configured further or are
  # started in user sessions.
  # programs.mtr.enable = true;
  # programs.gnupg.agent = {
  #   enable = true;
  #   enableSSHSupport = true;
  # };

  # List services that you want to enable:

  # Enable the OpenSSH daemon.
  services.openssh.enable = true;

  services.tailscale = {
    enable = true;
    openFirewall = true;
  };

  # Allow the laptop to connect using its existing SSH key.
  users.users.raphael.openssh.authorizedKeys.keys = [
    "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIFA6wfgk0XfDD9EIyBCbzkW0Hl44wVH3iyEdCeRKmP2U raphael@nixos"
  ];

  # Open ports in the firewall.
  networking.firewall.allowedTCPPorts = [
    1883
    53317
  ];
  networking.firewall.allowedUDPPorts = [
    1883
    53317
  ];
  # Or disable the firewall altogether.
  # networking.firewall.enable = false;

  # This value determines the NixOS release from which the default
  # settings for stateful data, like file locations and database versions
  # on your system were taken. It‘s perfectly fine and recommended to leave
  # this value at the release version of the first install of this system.
  # Before changing this value read the documentation for this option
  # (e.g. man configuration.nix or on https://nixos.org/nixos/options.html).
  system.stateVersion = "24.11"; # Did you read the comment?

  nix.settings.experimental-features = [
    "nix-command"
    "flakes"
  ];

  home-manager = {
    useGlobalPkgs = true;
    extraSpecialArgs = {
      inherit inputs;
      device = "desktop";
    };
    users = {
      "raphael" = import ./home.nix;
    };
  };
  programs.zsh.enable = true;
  users.defaultUserShell = pkgs.zsh;

  musnix.enable = true;

  programs.coolercontrol.enable = true;

}
