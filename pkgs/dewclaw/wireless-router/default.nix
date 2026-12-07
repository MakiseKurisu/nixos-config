{
  lib,
  release,
  target,
  arch,
  hostname,
  ip,
  kver ? null,
  service_ip,
  inputs,
  ...
}:

{
  imports = [
    (import ../../../modules/openwrt {
      inherit
        lib
        release
        target
        arch
        hostname
        ip
        kver
        inputs
        ;
    })
    (import ../../../modules/openwrt/router.nix {
      inherit lib arch release;
    })
    (import ../../../modules/openwrt/proxy.nix {
      inherit lib service_ip inputs;
    })
    (import ../../../modules/openwrt/dhcp.nix {
      inherit service_ip;
    })
    (import ../../../modules/openwrt/networks {
      inherit lib service_ip;
    })
    ../../../modules/openwrt/wireless.nix

    ./config.nix
  ];
}
