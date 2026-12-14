{
  config,
  lib,
  pkgs,
  inputs,
  options,
  ...
}:

{
  imports = [
    inputs.omniflake.flakes.sops-nix.nixosModules.sops
  ];

  sops = {
    defaultSopsFile = "${inputs.secrets}/nixos.yaml";
    secrets = {
      cloudflare_ddns = {
        restartUnits = [ "cloudflare-ddns.service" ];
      };
      v2ray_address = {
        restartUnits = [ "container@mwan-fast.service" ];
      };
      v2ray_port = {
        restartUnits = [ "container@mwan-fast.service" ];
      };
      v2ray_id = {
        restartUnits = [ "container@mwan-fast.service" ];
      };
      p15_private_key = {
        restartUnits = [
          "wg-quick-wg0.service"
          "wireguard-wg2.service"
        ];
      };
      wg2_private_key = {
        restartUnits = [ "wireguard-wg2.service" ];
      };
      clash_provider = {
        restartUnits = [ "container@mwan-fast.service" ];
      };
      garage_rpc_secret_file = {
        restartUnits = [ "garage.service" ];
      };
      lasuite_meet_livekit_keyfile = {
        restartUnits = [ "livekit.service" ];
      };
      keycloak_db_password = {
        restartUnits = [ "keycloak.service" ];
      };
    };
    templates = {
      "cloudflare_ddns.env" = {
        mode = "0444";
        content = ''
          CLOUDFLARE_API_TOKEN=${config.sops.placeholder.cloudflare_ddns}
        '';
      };
      "livekit.yaml" = {
        restartUnits = [ "livekit.service" ];
        content = builtins.toJSON {
          lasuite-meet = config.sops.placeholder.lasuite_meet_livekit_keyfile;
        };
      };
      "v2ray.json" = {
        restartUnits = [ "container@mwan-fast.service" ];
        content = builtins.toJSON {
          inbounds =[
            {
              port = 7899;
              protocol = "socks";
              settings = { udp = true; };
            }
          ];
          outbounds = [
            {
              protocol = "vmess";
              settings = {
                udp = true;
                vnext = [
                  {
                    address = config.sops.placeholder.v2ray_address;
                    port = config.sops.placeholder.v2ray_port;
                    users = [
                      {
                          id = config.sops.placeholder.v2ray_id;
                      }
                    ];
                  }
                ];
              };
            }
          ];
        };
      };
      "mihomo.yaml" = {
        restartUnits = [ "container@mwan-fast.service" ];
        content = builtins.toJSON {
          allow-lan = true;
          mode = "Global";
          find-process-mode = "off";
          log-level = "warning";
          unified-delay = true;
          tcp-concurrent = true;
          global-client-fingerprint = "random";
          geodata-mode = true;
          geodata-loader = "standard";
          geo-auto-update = true;

          external-controller = "0.0.0.0:9090";
          external-controller-cors = {
            allow-origins = ["*"];
            allow-private-network = true;
          };

          profile = {
            store-selected = true;
            store-fake-ip = true;
          };

          dns = {
            enable = false;
          };

          port = 7890;
          socks-port = 7891;
          mixed-port = 7892;
          redir-port = 7893;
          tproxy-port = 7894;

          proxy-providers = {
            clash = {
              type = "http";
              url = config.sops.placeholder.clash_provider;
              path = "/var/lib/private/mihomo/clash.yaml";
              interval = 3600;
            };
            backup = {
              type = "file";
              path = "/var/lib/private/mihomo/backup.yaml";
            };
          };

          proxy-groups = [
            {
              name = "DEFAULT";
              type = "url-test";
              url = "https://www.gstatic.com/generate_204";
              interval = 300;
              use = [
                "clash"
                "backup"
              ];
            }
            {
              name = "SELECT";
              type = "select";
              use = [
                "clash"
                "backup"
              ];
            }
            {
              name = "CLASH_LOW_LATENCY";
              type = "url-test";
              url = "https://www.gstatic.com/generate_204";
              interval = 300;
              filter = "^(香港|套餐到期：|剩余流量：|流量重置：|当前网址：)";
              use = [
                "clash"
              ];
            }
            {
              name = "CLASH_SELECT";
              type = "select";
              use = [
                "clash"
                "backup"
              ];
            }
            {
              name = "CLASH_TEST";
              type = "url-test";
              url = "https://www.gstatic.com/generate_204";
              interval = 300;
              use = [
                "clash"
              ];
            }
            {
              name = "BACKUP_SELECT";
              type = "select";
              use = [
                "backup"
              ];
            }
            {
              name = "BACKUP_TEST";
              type = "url-test";
              url = "https://www.gstatic.com/generate_204";
              interval = 300;
              use = [
                "backup"
              ];
            }
            {
              name = "LOAD_BALANCE";
              type = "load-balance";
              url = "https://www.gstatic.com/generate_204";
              interval = 300;
              strategy = "consistent-hashing";
              proxies = [
                "CLASH_LOW_LATENCY"
              ];
            }
          ];
        };
      };
    };
  };
}
