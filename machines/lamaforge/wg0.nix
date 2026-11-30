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

    lgoette.wg0.ip = "10.11.12.7";

    networking = {

      wireguard.interfaces.wg0 = {
        ips = [ "${config.lgoette.wg0.ip}/24" ];
        metric = 1412;
        # Path to the private key file
        privateKeyFile = toString /var/src/secrets/wireguard/private;

        peers = [

          {
            publicKey = "qBxrUEGSaf/P4MovOwoUO4PXOjznnWRjE7HoEyZMBBA=";
            allowedIPs = [
              "10.11.12.1"
              "10.11.12.5"
              "10.11.12.6"
              "10.11.12.8"
              "10.11.12.100"
            ];
            persistentKeepalive = 15;
            endpoint = "lamafarm.lasse-goette.de:53115";
          }

        ];

      };
    };
  };
}
