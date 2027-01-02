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
    ./base-base.nix
  ];

  hardware = {
    enableAllFirmware = true;
    bluetooth.enable = true;
    rasdaemon.enable = true;
  };

  networking.timeServers = options.networking.timeServers.default ++ [
    "ntp.ntsc.ac.cn"
    "cn.ntp.org.cn"
    "ntp1.nim.ac.cn"
    "ntp2.nim.ac.cn"
    "cn.pool.ntp.org"
    "ntp.aliyun.com"
    "ntp.tencent.com"
    "time.izatcloud.net"
    "time.gpsonextra.net"
    "hik-time.ys7.com"
    "time.ys7.com"
    "ntp.sjtu.edu.cn"
    "ntp.neu.edu.cn"
    "ntp.bupt.edu.cn"
    "ntp.shu.edu.cn"
    "ntp.tuna.tsinghua.edu.cn"
    "time.ustc.edu.cn"
    "ntp.fudan.edu.cn"
    "ntp.nju.edu.cn"
    "ntp.tongji.edu.cn"
    "stdtime.gov.hk"
    "time.smg.gov.mo"
  ];

  nix = {
    settings = {
      substituters = lib.mkBefore [
        "https://mirrors.tuna.tsinghua.edu.cn/nix-channels/store"
        "https://mirrors.ustc.edu.cn/nix-channels/store"
        "https://mirrors.sjtug.sjtu.edu.cn/nix-channels/store"
        "https://nix-community.cachix.org"
      ];
      trusted-public-keys = [
        "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
      ];
      http2 = false;
    };
  };

  nixpkgs = {
    config = {
      permittedInsecurePackages = [
        "electron-41.10.7"
        "intel-media-sdk-23.2.2"
        "openssl-1.1.1w"
        "ventoy-1.1.18"
      ];
      problems.handlers = {
        "gtk+".broken = "warn";
      };
    };
  };

  services.udev.extraRules = ''
    # disable USB auto suspend for Logitech, Inc. products
    ACTION=="bind", SUBSYSTEM=="usb", ENV{ID_USB_VENDOR_ID}=="046d", TEST=="power/control", ATTR{power/control}="on"
    # disable USB auto suspend for RDMCTMZT Alice 98
    ACTION=="bind", SUBSYSTEM=="usb", ENV{ID_USB_VENDOR_ID}=="36b0", ENV{ID_USB_MODEL_ID}=="300b", TEST=="power/control", ATTR{power/control}="on"
    # Allow user access for WinChipHead devices
    ACTION=="bind", SUBSYSTEM=="usb", ENV{ID_USB_VENDOR_ID}=="1a86", GROUP="wheel"
    # Allow user access for Qualcomm QDL devices
    ACTION=="bind", SUBSYSTEM=="usb", ENV{ID_USB_VENDOR_ID}=="05c6", ENV{ID_USB_MODEL_ID}=="9008", GROUP="wheel"
    # Allow user access for Fx2lafw devices
    ACTION=="bind", SUBSYSTEM=="usb", ENV{ID_USB_VENDOR_ID}=="1d50", ENV{ID_USB_MODEL_ID}=="608c", GROUP="wheel"
    # Allow user access for DreamSource devices
    ACTION=="bind", SUBSYSTEM=="usb", ENV{ID_USB_VENDOR_ID}=="2a0e", ENV{ID_USB_MODEL_ID}=="0020", GROUP="wheel"
    # Allow user access for Kingst devices
    ACTION=="bind", SUBSYSTEM=="usb", ENV{ID_USB_VENDOR_ID}=="77a1", ENV{ID_USB_MODEL_ID}=="01a2", GROUP="wheel"
    # Allow user access for SemiDrive devices
    ACTION=="bind", SUBSYSTEM=="usb", ENV{ID_USB_VENDOR_ID}=="18d1", ENV{ID_USB_MODEL_ID}=="4d00", GROUP="wheel"
    ACTION=="bind", SUBSYSTEM=="usb", ENV{ID_USB_VENDOR_ID}=="3273", ENV{ID_USB_MODEL_ID}=="0001", GROUP="wheel"
    ACTION=="bind", SUBSYSTEM=="usb", ENV{ID_USB_VENDOR_ID}=="3273", ENV{ID_USB_MODEL_ID}=="0002", GROUP="wheel"
  '';
  powerManagement = {
    enable = true;
    powertop = {
      enable = lib.mkDefault true;
      postStart = ''
        ${lib.getExe' config.systemd.package "udevadm"} trigger -c bind -s usb -a idVendor=046d
        ${lib.getExe' config.systemd.package "udevadm"} trigger -c bind -s usb -a idVendor=36b0 -a idProduct=300b
      '';
    };
  };

  services = {
    avahi = {
      enable = lib.mkDefault true;
      nssmdns4 = true;
      openFirewall = true;
      settings = {
        publish = {
          publish-addresses = true;
          publish-domain = true;
        };
      };
    };
    smartd.enable = true;
  };

  system = {
    autoUpgrade = {
      enable = true;
      flags = [
        "--upgrade-all"
      ];
      flake = "github:MakiseKurisu/nixos-config";
      operation = "boot";
      randomizedDelaySec = "5min";
      dates = "*-*~01 08:00:00";
    };
  };
}
