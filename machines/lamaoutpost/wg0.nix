{
  config,
  lib,
  pkgs,
  ...
}:
{
  options.lgoette.wg0.ip = lib.mkOption {
    type = lib.types.str;
    description = "WireGuard-IP dieser Maschine im 10.11.12.0/24-Netz";
  };

  config = {

    lgoette.wg0.ip = "10.11.12.6";

    boot.kernel.sysctl = {
      "net.ipv4.ip_forward" = 1;
      # "net.ipv6.conf.all.forwarding" = 1;
      # "net.ipv6.conf.all.proxy_ndp" = 1;
    };

    networking = {

      interfaces.wg0 = {
        mtu = 1412;
      };

      wireguard.interfaces.wg0 = {

        ips = [ "${config.lgoette.wg0.ip}/24" ];
        # Path to the private key file
        privateKeyFile = toString /var/src/secrets/wireguard/private;

        postSetup = ''
          ${pkgs.iptables}/bin/iptables -A FORWARD -i wg0 -j ACCEPT
          ${pkgs.iptables}/bin/iptables -A FORWARD -o wg0 -j ACCEPT
          ${pkgs.iptables}/bin/iptables -t nat -A POSTROUTING -o eth0 -j MASQUERADE
        '';

        postShutdown = ''
          ${pkgs.iptables}/bin/iptables -D FORWARD -i wg0 -j ACCEPT
          ${pkgs.iptables}/bin/iptables -D FORWARD -o wg0 -j ACCEPT
          ${pkgs.iptables}/bin/iptables -t nat -D POSTROUTING -o eth0 -j MASQUERADE
        '';

        peers = [

          # 10.11.12.6
          {
            publicKey = "qBxrUEGSaf/P4MovOwoUO4PXOjznnWRjE7HoEyZMBBA=";
            allowedIPs = [
              "10.11.12.1"
              "10.11.12.5"
              "10.11.12.7"
              "10.11.12.8"
              "10.11.12.100"
              "10.11.12.101"
              "192.168.176.2"
              "192.168.176.3"
              "192.168.176.10"
              "192.168.176.11"
              "192.168.176.12"
              "192.168.176.21"
              "192.168.78.0/24"
            ]; # IP's of Lasse's devices (192.168.176.0/24)
            persistentKeepalive = 15;
            endpoint = "lamafarm.lasse-goette.de:53115";
          }

        ];

      };
    };
  };
}
