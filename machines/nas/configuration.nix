{
  config,
  pkgs,
  lib,
  inputs,
  ...
}:

{
  imports = [
    ../../modules/zone/home.nix

    ../../modules/base.nix
    ../../modules/sops.nix
    ../../modules/file-share.nix
    #../../modules/desktop.nix
    ../../modules/podman.nix
    ../../modules/intel-base.nix
    ../../modules/kernel.nix
    ../../modules/network.nix
    #../../modules/nvidia.nix
    ../../modules/packages-base.nix
    ../../modules/users-base.nix
    ../../modules/virtualization-base.nix
    ../../modules/impermanence.nix
    ../../modules/wwan.nix
    ../../modules/router.nix

    #../../modules/nfs-nas.nix
    # ../../modules/nfs-app01.nix
    #../../modules/wireguard.nix

    ../../modules/pr/pico-rpa.nix

    ./mwan-fast.nix
    ./mwan-slow.nix
    ./technitium.nix
    ./samba-ad.nix
    inputs.omniflake.flakes.disko.nixosModules.disko
    ./disko.nix
    ./hardware-configuration.nix
  ];

  boot = {
    kernelModules = [
      "nct6775"
      "w83627hf_wdt"
    ];
    extraModulePackages = with config.boot.kernelPackages; [ r8125 ];
    blacklistedKernelModules = [ "r8169" ];
  };

  environment.sessionVariables = {
    LIBVA_DRIVER_NAME = "iHD";
  };

  hardware = {
    graphics = {
      extraPackages = with pkgs; [
        # OpenCL filter support on 12th gen or newer
        # intel-compute-runtime
        # OpenCL filter support up to 11th gen
        # see: https://github.com/NixOS/nixpkgs/issues/356535
        intel-compute-runtime-legacy1

        # VAAPI on 5th gen or newer. LIBVA_DRIVER_NAME=iHD
        intel-media-driver
        # VAAPI up to 4th gen. LIBVA_DRIVER_NAME=i965
        # intel-vaapi-driver

        # QSV on 11th gen or newer
        # vpl-gpu-rt
        # QSV up to 11th gen
        intel-media-sdk
      ];
    };
  };

  # OpenWrt in Incus provides DNS and DHCP after the bridges finish STP convergence.
  # Keep retrying through that delay instead of gating boot on network-online.target.
  systemd.services = {
    nginx.unitConfig.StartLimitIntervalSec = lib.mkForce 0;
    upsd = {
      unitConfig.StartLimitIntervalSec = lib.mkForce 0;
      serviceConfig = {
        Restart = "on-failure";
        RestartSec = "10s";
      };
    };
  };

  power.ups = {
    enable = true;
    mode = "netserver";
    openFirewall = true;
    package = pkgs.nut.override {
      withApcModbus = true;
    };
    users = {
      admin = {
        actions = [
          "set"
          "fsd"
        ];
        instcmds = [ "all" ];
        passwordFile = "/var/lib/ups/adminPassword";
        upsmon = "primary";
      };
      guest = {
        passwordFile = "${pkgs.writeText "ups-guest.txt" "guest"}";
        upsmon = "secondary";
      };
    };
    ups = {
      SMT1500I = {
        driver = "apc_modbus";
        port = "auto";
        directives = [
          "vendorid = 051d"
          "productid = 0003"
          "serial = AS1844233579"
        ];
      };
    };
    upsd = {
      listen = [
        {
          address = "127.0.0.1";
        }
        {
          address = "192.168.9.3";
        }
      ];
    };
    upsmon = {
      monitor = {
        SMT1500I = {
          system = "SMT1500I";
          type = "primary";
          user = "admin";
        };
      };
    };
  };

  security.acme = {
    acceptTerms = true;
    defaults.email = "yuntian@protoducer.com";
    certs."protoducer.com" = {
      dnsProvider = "cloudflare";
      # LAN DNS serves protoducer.com locally without its public SOA record.
      dnsResolver = "1.1.1.1:53";
      # The existing token needs Zone:Read and DNS:Edit for protoducer.com.
      credentialFiles.CF_DNS_API_TOKEN_FILE = config.sops.secrets.cloudflare_ddns.path;
      extraDomainNames = [
        "*.protoducer.com"
        "*.s3api.protoducer.com"
        "*.s3web.protoducer.com"
      ];
      group = config.services.nginx.group;
    };
  };

  services = {
    nfs.server = {
      exports = ''
        /media         192.168.9.0/24(rw,fsid=0,no_subtree_check)
        /media/backup  192.168.9.0/24(rw,nohide,insecure,no_subtree_check)
        /media/raid    192.168.9.0/24(rw,nohide,insecure,no_subtree_check)
      '';
    };

    samba = {
      settings = {
        backup = {
          path = "/media/backup";
          browseable = "yes";
          "read only" = "no";
          "guest ok" = "no";
          "create mask" = "0644";
          "directory mask" = "0755";
          "force user" = "excalibur";
          "force group" = "users";
          "acl allow execute always" = "yes";
        };
        raid = {
          path = "/media/raid";
          browseable = "yes";
          "read only" = "no";
          "guest ok" = "no";
          "create mask" = "0644";
          "directory mask" = "0755";
          "force user" = "excalibur";
          "force group" = "users";
          "acl allow execute always" = "yes";
        };
      };
    };

    beszel = {
      hub = {
        enable = true;
        environment = {
          APP_URL = "https://beszel.protoducer.com";
        };
      };
      agent = {
        enable = true;
        environment = {
          KEY = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIBA8itcPg2XlHgWcPJERz4+WNHNxTgfKOi+uF4TBCkSP";
          TOKEN = "91b1a1c7-9e10-4466-8666-7dfe90330d58";
          HUB_URL = "https://beszel.protoducer.com";
        };
        smartmon.enable = true;
      };
    };

    collabora-online = {
      enable = false;
    };

    garage = {
      enable = true;
      package = pkgs.garage_2;
      settings = {
        allow_world_readable_secrets = true;
        replication_factor = 1;
        rpc_bind_addr = "127.0.0.1:3901";
        rpc_secret_file = "/run/credentials/garage.service/rpc_secret";
        s3_api = {
          api_bind_addr = "127.0.0.1:3900";
          root_domain = ".api.s3.protoducer.com";
          s3_region = "garage";
        };
        s3_web = {
          bind_addr = "127.0.0.1:3902";
          root_domain = ".web.s3.protoducer.com";
        };
      };
    };

    jellyfin.enable = true;

    home-assistant = {
      enable = true;
      extraPackages =
        python3Packages: with python3Packages; [
          gtts
          ibeacon-ble
        ];
      extraComponents = [
        "bluetooth"
        "command_line"
        "default_config"
        "ffmpeg"
        "homekit"
        "jellyfin"
        "keyboard_remote"
        "logger"
        "met"
        "mobile_app"
        "open_meteo"
        "ping"
        "radio_browser"
        "shell_command"
        "vlc"
        "wake_on_lan"
        "whisper"
        "workday"
        "wyoming"
        "xiaomi_aqara"
        "xiaomi_ble"
        "xiaomi_miio"
        "zeroconf"
      ];
      config = {
        automation = "!include automations.yaml";
        default_config = { };
        frontend = {
          themes = "!include_dir_merge_named themes";
        };
        http = {
          use_x_forwarded_for = true;
          trusted_proxies = [ "127.0.0.1" ];
        };
        homeassistant = {
          debug = false;
          unit_system = "metric";
          name = "Home";
          external_url = "https://ha.protoducer.com";
          internal_url = "https://ha.protoducer.com";
        };
        keyboard_remote = {
          device_name = "Chromecast Remote";
          type = "key_down";
        };
        logger = {
          default = "warning";
        };
      };
      configWritable = true;
      customComponents = with pkgs.home-assistant-custom-components; [
        pkgs.home-assistant-custom-components.xiaomi_home
        tuya_local
        ntfy
        bodymiscale
        smartir
        midea_ac_lan
        xiaomi_gateway3
        pkgs.home-assistant-custom-components.xiaomi_miot
      ];
    };

    keycloak = {
      enable = true;
      database = {
        createLocally = true;
        passwordFile = config.sops.secrets.keycloak_db_password.path;
      };
      settings = {
        hostname = "keycloak.protoducer.com";
        http-enabled = true;
        http-host = "127.0.0.1";
        http-port = 8081;
        https-port = 0;
        proxy-headers = "xforwarded";
      };
    };

    lasuite-docs = {
      enable = true;
      domain = "docs.protoducer.com";
      s3Url = "https://s3api.protoducer.com/lasuite-docs/";
      postgresql.createLocally = true;
      redis.createLocally = true;
    };

    lasuite-drive = {
      enable = true;
      domain = "drive.protoducer.com";
      s3Url = "https://s3api.protoducer.com/lasuite-drive/";
      postgresql.createLocally = true;
      redis.createLocally = true;
    };

    lasuite-meet = {
      enable = true;
      domain = "meet.protoducer.com";
      livekit.keyFile = config.sops.templates."livekit.yaml".path;
      postgresql.createLocally = true;
      redis.createLocally = true;
    };

    librespeed = {
      enable = true;
      domain = "speed.protoducer.com";
      frontend = {
        enable = true;
        contactEmail = "admin@protoducer.com";
      };
    };

    meshcentral = {
      enable = true;
      settings = {
        settings = {
          cert = "mc.protoducer.com";
          port = 4430;
          portBind = "127.0.0.1";
          aliasPort = 443;
          redirPort = 0;
        };
      };
    };

    nextcloud = {
      config = {
        adminuser = "Excalibur";
        adminpassFile = "${pkgs.writeText "adminpass" "adminpass"}";
        dbtype = "sqlite";
      };
      enable = false;
      hostName = "nc.protoducer.com";
      notify_push.enable = false;
    };

    nginx = {
      virtualHosts =
        let
          https =
            host:
            host
            // {
              useACMEHost = "protoducer.com";
              kTLS = true;
              forceSSL = true;
            };
        in
        {
          "_" = https { locations."/".return = "404"; };
          "apt.protoducer.com" = https { locations."/".proxyPass = "http://127.0.0.1:3142/"; };
          "aria.protoducer.com" = https {
            locations = {
              "/".root = "${pkgs.ariang}/share/ariang/";
              "/jsonrpc" = {
                proxyPass = "http://mwan-slow.protoducer.com:6800/jsonrpc";
                extraConfig = ''
                  add_header 'Access-Control-Allow-Origin' '*' always;
                '';
              };
            };
          };
          "beszel.protoducer.com" = https {
            locations."/" = {
              proxyPass = "http://127.0.0.1:8090/";
              proxyWebsockets = true;
            };
          };
          "co.protoducer.com" = https {
            locations = {
              "^~ /browser".proxyPass = "http://127.0.0.1:${toString config.services.collabora-online.port}";
              "^~ /hosting/discovery".proxyPass =
                "http://127.0.0.1:${toString config.services.collabora-online.port}";
              "^~ /hosting/capabilities".proxyPass =
                "http://127.0.0.1:${toString config.services.collabora-online.port}";
              "~ ^/cool/(.*)/ws$" = {
                proxyPass = "http://127.0.0.1:${toString config.services.collabora-online.port}";
                proxyWebsockets = true;
              };
              "~ ^/cool".proxyPass = "http://127.0.0.1:${toString config.services.collabora-online.port}";
              "^~ /cool/adminws" = {
                proxyPass = "http://127.0.0.1:${toString config.services.collabora-online.port}";
                proxyWebsockets = true;
              };
            };
          };
          "dns.protoducer.com" = https {
            locations."/" = {
              # technitium.protoducer.com confuses nginx with different VLANs
              proxyPass = "http://192.168.9.7:5380/";
              extraConfig = ''
                client_max_body_size 512M;
              '';
            };
          };
          "docs.protoducer.com" = https { };
          "drive.protoducer.com" = https { };
          "jf.protoducer.com" = https {
            locations."/" = {
              proxyWebsockets = true;
              proxyPass = "http://127.0.0.1:8096/";
            };
          };
          "ol.protoducer.com" = https { locations."/".proxyPass = "http://127.0.0.1:5244/"; };
          "proxy.protoducer.com" = https {
            locations."/" = {
              proxyWebsockets = true;
              proxyPass = "http://mwan-fast.protoducer.com:9090/";
            };
          };
          "ha.protoducer.com" = https {
            locations."/" = {
              proxyWebsockets = true;
              proxyPass = "http://127.0.0.1:8123/";
            };
          };
          "keycloak.protoducer.com" = https { locations."/".proxyPass = "http://127.0.0.1:8081/"; };
          "dls.protoducer.com" = https { locations."/".proxyPass = "https://127.0.0.1:8001/"; };
          "downloads.protoducer.com" = https {
            locations."/" = {
              root = "/media/raid/downloads.protoducer.com";
              extraConfig = ''
                autoindex on;
              '';
            };
          };
          "mc.protoducer.com" = https {
            locations."/" = {
              proxyWebsockets = true;
              proxyPass = "https://127.0.0.1:4430/";
            };
          };
          "meet.protoducer.com" = https { };
          "${config.services.nextcloud.hostName}" = https { };
          "oc.protoducer.com" = https {
            locations."/".proxyPass =
              "https://${config.services.opencloud.address}:${toString config.services.opencloud.port}/";
          };
          "pico.protoducer.com" = https {
            locations."/" = {
              proxyWebsockets = true;
              proxyPass = "http://127.0.0.1:14500/";
            };
          };
          "s3admin.protoducer.com" = https { locations."/".proxyPass = "http://127.0.0.1:3903/"; };
          "s3api.protoducer.com" = https {
            serverAliases = [ "*.s3api.protoducer.com" ];
            locations."/".proxyPass = "http://127.0.0.1:3900/";
          };
          "s3web.protoducer.com" = https {
            serverAliases = [ "*.s3web.protoducer.com" ];
            locations."/".proxyPass = "http://127.0.0.1:3902/";
          };
          "speed.protoducer.com" = https { };
          "uptime.protoducer.com" = https { locations."/".proxyPass = "http://127.0.0.1:3001/"; };
        };
    };

    opencloud = {
      enable = true;
      url = "https://oc.protoducer.com";
      environment = {
        STORAGE_USERS_POSIX_WATCH_FS = "true";
        IDM_ADMIN_PASSWORD = "admin";
        COLLABORATION_APP_NAME = "CollaboraOnline";
        COLLABORATION_APP_PRODUCT = "Collabora";
        COLLABORATION_APP_ADDR = "https://co.protoducer.com";
        COLLABORATION_APP_INSECURE = "true";
        COLLABORATION_WOPI_SRC = "https://wopi.protoducer.com";
      };
    };

    pipewire = {
      enable = true;
      alsa = {
        enable = true;
        support32Bit = true;
      };
      pulse.enable = true;
      jack.enable = true;
    };

    pico-remote-play-assistant = {
      enable = true;
      package = pkgs.pr-pico-rpa.pico-remote-play-assistant;
      openFirewall = true;
      cjkfonts = true;
      xpra = {
        package = pkgs.pr-pico-rpa.xpra;
        auth = "none";
      };
    };

    udev.extraRules = ''
      ACTION=="add", SUBSYSTEM=="watchdog", ENV{DEVPATH}=="/devices/virtual/watchdog/watchdog*", SYMLINK+="watchdog"
    '';

    uptime-kuma.enable = true;
  };

  systemd.services = {
    apt-cacher-ng = {
      script = ''
        set -eu
        ${lib.getExe pkgs.apt-cacher-ng} -c ${pkgs.writeTextDir "acng.conf" (lib.readFile ../../configs/acng/acng.conf)} \
          "SupportDir=${pkgs.apt-cacher-ng}/lib/apt-cacher-ng/" \
          "LocalDirs=acng-doc ${pkgs.apt-cacher-ng}/share/doc/apt-cacher-ng/"
      '';
      serviceConfig = {
        Type = "exec";
        DynamicUser = true;
        CacheDirectory = "apt-cacher-ng";
        LogsDirectory = "apt-cacher-ng";
        RuntimeDirectory = "apt-cacher-ng";
      };
      wantedBy = [ "multi-user.target" ];
    };
    e1000e = {
      script = ''
        set -eu
        ${lib.getExe pkgs.ethtool} -K eno1 tso off
      '';
      serviceConfig = {
        Type = "oneshot";
      };
      wantedBy = [ "sys-subsystem-net-devices-eno1.device" ];
    };
    garage = {
      serviceConfig = {
        LoadCredential = [
          "rpc_secret:${config.sops.secrets.garage_rpc_secret_file.path}"
        ];
      };
    };
    keycloak = {
      serviceConfig = {
        TimeoutStartSec = "10m";
      };
    };
    lasuite-docs = {
      serviceConfig = {
        TimeoutStartSec = "10m";
      };
    };
    opencloud = {
      path = [ pkgs.inotify-tools ];
    };
    openlist = {
      after = [
        "network.target"
      ];
      script = ''
        set -eu
        ${lib.getExe pkgs.openlist} server --data /var/lib/openlist
      '';
      serviceConfig = {
        Type = "simple";
        Restart = "on-failure";
        DynamicUser = true;
        StateDirectory = "openlist";
        WorkingDirectory = "/var/lib/openlist";
        ReadWritePaths = [
          "/media/raid/OpenList"
        ];
      };
      wantedBy = [ "multi-user.target" ];
    };
  };

  networking.interfaces.eno1.useDHCP = false;
  networking.interfaces.eno2.useDHCP = false;
  networking.interfaces.enp7s0.useDHCP = false;

  # only enable those for xiaomi_home login
  # services.avahi.hostName = "homeassistant";
  # networking.firewall.allowedTCPPorts = [ 8123 ];

  systemd.network = {
    netdevs = {
      "20-br0" = {
        netdevConfig = {
          Kind = "bridge";
          Name = "br0";
        };
        bridgeConfig = {
          STP = true;
          VLANFiltering = true;
        };
      };
    };
    networks = {
      "30-eno1" = {
        matchConfig.Name = "eno1";
        networkConfig.Bridge = "br0";
        linkConfig.RequiredForOnline = "enslaved";
        bridgeVLANs = [
          {
            PVID = 1;
            EgressUntagged = 1;
          }
          {
            VLAN = 10;
          }
          {
            VLAN = 20;
          }
          {
            VLAN = 30;
          }
          {
            VLAN = 40;
          }
        ];
      };
      "30-eno2" = {
        matchConfig.Name = "eno2";
        networkConfig.Bridge = "br0";
        linkConfig.RequiredForOnline = "enslaved";
        bridgeVLANs = [
          {
            PVID = 1;
            EgressUntagged = 1;
          }
          {
            VLAN = 10;
          }
          {
            VLAN = 20;
          }
          {
            VLAN = 30;
          }
          {
            VLAN = 40;
          }
        ];
      };
      "30-enp7s0" = {
        matchConfig.Name = "enp7s0";
        networkConfig.Bridge = "br0";
        linkConfig.RequiredForOnline = "enslaved";
        bridgeVLANs = [
          {
            PVID = 1;
            EgressUntagged = 1;
          }
          {
            VLAN = 10;
          }
          {
            VLAN = 20;
          }
          {
            VLAN = 30;
          }
          {
            VLAN = 40;
          }
        ];
      };
      "40-br0" = {
        matchConfig.Name = "br0";
        networkConfig = {
          LinkLocalAddressing = false;
          DHCP = false;
          LLDP = false;
          EmitLLDP = false;
          IPv6AcceptRA = false;
          IPv6SendRA = false;
        };
        bridgeConfig = {
          HairPin = true;
        };
        bridgeVLANs = [
          {
            PVID = 1;
            EgressUntagged = 1;
          }
          {
            VLAN = 10;
          }
          {
            VLAN = 20;
          }
          {
            VLAN = 30;
          }
          {
            VLAN = 40;
          }
        ];
        vlan = [
          "vlan20"
          "vlan30"
        ];
        linkConfig = {
          RequiredForOnline = false;
        };
      };
      "50-vlan20" = {
        matchConfig.Name = "vlan20";
        networkConfig = {
          DHCP = true;
          Domains = "protoducer.com vamrs.org";
          Address = "192.168.9.3/24";
        };
        linkConfig = {
          RequiredForOnline = false;
        };
      };
      "50-vlan30" = {
        matchConfig.Name = "vlan30";
        networkConfig = {
          DHCP = true;
          Domains = "protoducer.com vamrs.org";
          Address = "192.168.8.3/24";
        };
        linkConfig = {
          RequiredForOnline = false;
        };
      };
    };
  };

  environment = {
    systemPackages = with pkgs; [
      duplicacy
    ];
  };

  # systemd.services.duplicacy = {
  #   environment = {
  #     https_proxy = "socks5://10.0.20.1:1080";
  #   };
  #   script = ''
  #     set -eu
  #     ${pkgs.duplicacy}/bin/duplicacy copy -from local -to gcd -threads 2
  #   '';
  #   serviceConfig = {
  #     Type = "exec";
  #     User = "excalibur";
  #     Group = "users";
  #     WorkingDirectory = "~";
  #   };
  #   wantedBy = [ "multi-user.target" ];
  # };

  networking.hostName = "nas";
  system.stateVersion = "25.05";
}
