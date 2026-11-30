{
  pkgs,
  config,
  flake-self,
  ...
}:
{
  imports = [
    ../../users/lasse.nix
    ../../users/root.nix
    ./wg0.nix
  ];

  mayniklas = {
    var.mainUser = "lasse";
    locale.enable = true;
    nix-common = {
      enable = true;
      disable-cache = false;
    };
    cloud-provider-default.proxmox.enable = true;
    zsh.enable = true;
  };

  # Home Manager configuration
  home-manager = {
    # DON'T set useGlobalPackages! It's not necessary in newer
    # home-manager versions and does not work with configs using
    # nixpkgs.config`
    useUserPackages = true;

    extraSpecialArgs = {
      # Pass all flake inputs to home-manager modules aswell so we can use them
      # there.
      inherit flake-self;
      # Pass system configuration (top-level "config") to home-manager modules,
      # so we can access it's values for conditional statements
      system-config = config;
    }
    // flake-self.inputs;

    users.lasse = flake-self.homeProfiles.server;
  };

  # Enable the OpenSSH daemon.
  services.openssh = {
    enable = true;
    startWhenNeeded = true;
    settings = {
      PasswordAuthentication = false;
      KbdInteractiveAuthentication = false;
    };
    listenAddresses = [
      {
        addr = "0.0.0.0";
        port = 50937;
      }
    ];
  };

  lgoette.local-llm.enable = true;

  services.getty.autologinUser = "root";

  networking = {
    hostName = "lamaforge";
    enableIPv6 = false;
    nameservers = [
      "1.1.1.1"
      "8.8.8.8"
    ];

    firewall.allowedTCPPorts = [ 50937 ];
  };

  environment.systemPackages = with pkgs; [
    tmux
    claude-code
    claude-sandbox
    claude-monitor
  ];

  boot.binfmt.emulatedSystems = [ "aarch64-linux" ]; # allows building ARM stuff

  # Use KVM / QEMU
  services.qemuGuest.enable = true;

  clan.core.networking.targetHost = "10.11.12.7:50937";

}
