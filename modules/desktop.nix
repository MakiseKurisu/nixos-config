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
    ./pr/ghidra-mcp.nix
    ./pr/vscode-jsonnet.nix
    ./hyprland.nix
    ./waybar.nix
    inputs.omniflake.flakes.nixified-ai.nixosModules.comfyui
  ];

  boot = {
    binfmt = {
      preferStaticEmulators = true;
      emulatedSystems = [
        (lib.mkIf (pkgs.stdenv.hostPlatform.system != "aarch64-linux") "aarch64-linux")
        (lib.mkIf (pkgs.stdenv.hostPlatform.system == "x86_64-linux") "riscv64-linux")
        (lib.mkIf (pkgs.stdenv.hostPlatform.system == "x86_64-linux") "x86_64-windows")
        (lib.mkIf (pkgs.stdenv.hostPlatform.system == "x86_64-linux") "i686-windows")
      ];
    };
    kernelModules = [
      "ntsync"
    ];
  };

  environment = {
    etc = {
      "greetd/environments".text = ''
        hyprland
        bash
      '';
      # https://discourse.nixos.org/t/hyprland-dolphin-file-manager-trying-to-open-an-image-asks-for-a-program-to-use-for-open-it/69824/3
      # https://github.com/NixOS/nixpkgs/issues/409986
      # Run `rm -rf ~/.cache/ksyscoca* && kbuildsycoca6`
      "xdg/menus/applications.menu".source =
        "${pkgs.kdePackages.plasma-workspace}/etc/xdg/menus/plasma-applications.menu";
    };
    variables = {
      MOZ_ENABLE_WAYLAND = "1";
      MOZ_WEBRENDER = "1";
      MOZ_USE_XINPUT2 = "1";
      XDG_SESSION_TYPE = "wayland";
      NIXOS_OZONE_WL = "1";
      QT_QPA_PLATFORM = "wayland;xcb";
      CLUTTER_BACKEND = "wayland";
      SDL_VIDEODRIVER = "wayland,x11,windows";
      DXVK_CONFIG = "dxgi.customDeviceDesc = 'AMD Radeon Graphics (RADV VANGOGH)'";
    };
    sessionVariables = {
      EDITOR = "nano";
      VISUAL = "nano";
      BROWSER = "firefox";
      TERMINAL = "kitty";
      NIX_AUTO_RUN = "1";
      ARRPC_NO_PROCESS_SCANNING = "1";

      QT_IM_MODULE = "fcitx";
      QT_IM_MODULES = "wayland;fcitx;ibus";
    };
    systemPackages = with pkgs; [
      android-tools
      apache-directory-studio
      ardour
      audacity
      nur.repos.xddxdd.baidunetdisk
      (bottles.override (previous: {
        removeWarningPopup = true;
      }))
      brightnessctl
      cachix
      crosspipe
      darktable
      deploy-rs
      devcontainer
      (nur.repos.jeffguorg.dingtalk.overrideAttrs (previous: {
        postFixup = (previous.postFixup or "") + ''
          echo "9.9.99-Release.9999999" > $out/version
        '';
      }))
      feishu
      filezilla
      freecad
      gimp-with-plugins
      git-repo
      grim
      gsettings-desktop-schemas
      (lib.mkIf (pkgs.stdenv.hostPlatform.system == "x86_64-linux") heroic)
      hyprcursor
      jsonnet
      jsonnet-language-server
      kicad
      kdePackages.ark
      kdePackages.baloo-widgets
      kdePackages.breeze
      kdePackages.breeze-icons
      kdePackages.breeze-gtk
      kdePackages.dolphin
      kdePackages.dolphin-plugins
      kdePackages.kcalc
      kdePackages.kdegraphics-thumbnailers
      kdePackages.kde-cli-tools
      kdePackages.kio
      kdePackages.kio-admin
      kdePackages.kio-extras
      kdePackages.kio-fuse
      kdePackages.konsole
      kdePackages.qtwayland
      lmms
      mattermost-desktop
      mob
      musescore
      muse-sounds-manager
      inputs.omniflake.flakes.nixpkgs-multiverse.packages.${pkgs.stdenv.hostPlatform.system}.mvs
      naps2
      nixd
      nixfmt
      nomacs
      nwg-bar
      nwg-menu
      nwg-look
      nwg-panel
      nwg-hello
      nwg-drawer
      nwg-displays
      nwg-launchers
      nwg-dock-hyprland
      opencode-desktop
      (lib.mkIf (pkgs.stdenv.hostPlatform.system == "x86_64-linux") openscad-unstable)
      (opentofu.withPlugins (
        p: with p; [
          cloudflare_cloudflare
          integrations_github
          lxc_incus
          oracle_oci
          carlpett_sops
        ]
      ))
      pinentry-qt
      piper
      protonplus
      pwvucontrol
      pkgs.mvs.tip.qq
      sc-controller
      selectdefaultapplication
      shotcut
      (lib.mkIf (pkgs.stdenv.hostPlatform.system == "x86_64-linux") slack)
      slurp
      sops
      sweethome3d
      telegram-desktop
      teams-for-linux
      ventoy-full
      virt-viewer
      wechat
      wemeet
      wev
      wlr-randr
      wireguard-tools
      wsmancli
      xxd
    ];
  };

  fonts = {
    enableGhostscriptFonts = true;
    fontDir.enable = true;
    packages =
      with pkgs;
      [
        cantarell-fonts
        twitter-color-emoji
        meslo-lgs-nf
        gentium
        source-code-pro
        source-sans-pro
        source-serif-pro
        noto-fonts
        noto-fonts-cjk-sans
        noto-fonts-cjk-serif
        noto-fonts-color-emoji
        noto-fonts-emoji-blob-bin
        noto-fonts-monochrome-emoji
        liberation_ttf
        fira-code
        fira-code-symbols
        mplus-outline-fonts.githubRelease
        dina-font
        proggyfonts
        font-awesome
        nur.repos.DzmingLi.windows-fonts
        nur.repos.chillcicada.font-office
        nur.repos.chillcicada.font-typst-math
        nur.repos.chillcicada.ttf-ms-win10
        nur.repos.chillcicada.ttf-ms-win10-sc-sup
        nur.repos.chillcicada.ttf-wps-fonts
        wqy_zenhei
        wqy_microhei
      ]
      ++ builtins.filter lib.attrsets.isDerivation (builtins.attrValues pkgs.nerd-fonts);
    enableDefaultPackages = true;
    fontconfig = {
      defaultFonts = {
        emoji = [ "Noto Color Emoji" ];
        serif = [
          "Source Serif Pro"
          "Noto Serif CJK SC"
        ];
        sansSerif = [
          "Source Sans Pro"
          "Noto Sans CJK SC"
        ];
        monospace = [
          "Source Code Pro"
          "Noto Sans Mono CJK SC"
        ];
      };
    };
  };

  hardware = {
    keyboard.qmk.enable = true;
    sane = {
      enable = true;
      extraBackends = with pkgs; [
        (lib.mkIf (pkgs.stdenv.hostPlatform.system == "x86_64-linux") (
          epsonscan2.override {
            withNonFreePlugins = true;
          }
        ))
        hplipWithPlugin
        sane-airscan
      ];
    };
  };

  programs = {
    appimage = {
      enable = true;
      binfmt = true;
    };
    bash.blesh.enable = true;
    dconf.enable = true;
    devenv.enable = true;
    ente-auth.enable = true;
    entropy.enable = true;
    firefox.enable = true;
    flashrom.enable = true;
    gamemode = {
      enable = true;
    };
    gamescope = {
      enable = true;
      capSysNice = true;
    };
    ghidra = {
      enable = true;
      package = pkgs.pr-ghidra-mcp.ghidra.withExtensions (
        p: with p; [
          findcrypt
          ghidra-firmware-utils
          ghidra-mcp
          gnudisassembler
          machinelearning
        ]
      );
    };
    gnupg.agent = {
      pinentryPackage = pkgs.pinentry-qt;
    };
    hyprland.enable = true;
    moonlight-qt = {
      enable = true;
      capSysNice = true;
    };
    nm-applet.enable = true;
    seahorse.enable = true;
    solaar = {
      enable = true;
      userService.enable = true;
    };
    steam = {
      enable = (pkgs.stdenv.hostPlatform.system == "x86_64-linux");
      package = pkgs.steam.override {
        extraEnv = {
          GAMEMODERUN = 1;
          MANGOHUD = 1;
          PROTON_DLSS_UPGRADE = 1;
          PROTON_FSR3_UPGRADE = 1;
          PROTON_FSR4_UPGRADE = 1;
          PROTON_XESS_UPGRADE = 1;
        };
      };
      remotePlay.openFirewall = true; # Open ports in the firewall for Steam Remote Play
      dedicatedServer.openFirewall = true; # Open ports in the firewall for Source Dedicated Server
      localNetworkGameTransfers.openFirewall = true;
      gamescopeSession.enable = true;
      extest.enable = true;
      extraPackages = with pkgs; [
        mangohud
        gamescope-wsi
        gamemode
      ];
      extraCompatPackages = [
        pkgs.proton-ge-bin
        pkgs.dwproton-bin
      ];
      protontricks.enable = true;
    };
    system-config-printer.enable = true;
    virt-manager.enable = true;
    vlc.enable = true;
    wireshark = {
      enable = true;
      package = pkgs.wireshark;
    };
  };

  security = {
    polkit.enable = true;
    rtkit.enable = true;
    pam.services = {
      greetd = {
        enableGnomeKeyring = true;
        kwallet.enable = true;
      };
      greetd-password = {
        enableGnomeKeyring = true;
        kwallet.enable = true;
      };
      login = {
        enableGnomeKeyring = true;
        kwallet.enable = true;
      };
    };
  };

  services = {
    ananicy = {
      enable = true;
      package = pkgs.ananicy-cpp;
      rulesProvider = pkgs.ananicy-cpp;
    };
    aria2 = {
      enable = true;
      rpcSecretFile = pkgs.writeText "aria2-rpc-token.txt" "P3TERX";
    };
    blueman.enable = true;
    bootvine.enable = true;
    displayManager.regreet.enable = true;
    envfs.enable = true;
    flatpak.enable = true;
    fwupd.enable = true;
    greetd = {
      enable = true;
      settings = {
        default_session.command =
          let
            greetdConfig = pkgs.writeText "greetd-config.lua" ''
              hl.on("hyprland.start", function()
                hl.exec_cmd("${lib.getExe config.services.displayManager.regreet.package}; hyprctl dispatch 'hl.dsp.exit()'")
              end)
              hl.animation({ leaf = "global", enabled = false })
              hl.config({
                misc = {
                    force_default_wallpaper = 2
                },
              })
              local mainMod = "SUPER"
              hl.bind(mainMod .. " + M", hl.dsp.exec_cmd("command -v hyprshutdown >/dev/null 2>&1 && hyprshutdown || hyprctl dispatch 'hl.dsp.exit()'"))
              hl.monitor({ output = "VGA-1", disabled = true })
              hl.monitor({ output = "HDMI-A-2", disabled = true })
            '';
          in
          "${lib.getExe' pkgs.dbus "dbus-run-session"} ${lib.getExe' pkgs.hyprland "start-hyprland"} -- --config ${greetdConfig}";
      };
    };
    gvfs.enable = true;
    gnome.gnome-keyring.enable = true;
    keyd = {
      enable = true;
      keyboards.default = {
        ids = [ "*" ];
        settings = {
          global.disable_modifier_guard = 1;
          main = {
            "leftmeta+leftshift+f23" = "layer(fn)";
          };
          fn = {
            f9 = "playpause";
            f10 = "mute";
            f11 = "volumedown";
            f12 = "volumeup";
            pageup = "home";
            pagedown = "end";
          };
        };
      };
    };
    locate.enable = true;
    logind.settings.Login.HandleLidSwitch = "ignore";
    mpd = {
      enable = true;
      startWhenNeeded = true;
    };
    pipewire = {
      enable = true;
      alsa = {
        enable = true;
        support32Bit = true;
      };
      pulse.enable = true;
    };
    printing = {
      enable = true;
      drivers = with pkgs; [
        gutenprint
        hplipWithPlugin
        epson-escpr
        epson-escpr2
      ];
    };
    ratbagd.enable = true;
    rpcbind.enable = true; # needed for NFS
    sunshine = {
      enable = true;
      capSysAdmin = true;
      openFirewall = true;
    };
    udisks2.enable = true;
    udev.extraRules = ''
      ACTION=="change" KERNEL=="card*", SUBSYSTEM=="drm", SUBSYSTEMS=="pci", DRIVERS=="i915", SYMLINK+="dri/card-intel"
      ACTION=="change" KERNEL=="card*", SUBSYSTEM=="drm", SUBSYSTEMS=="pci", DRIVERS=="amdgpu", SYMLINK+="dri/card-amd"
      ACTION=="change" KERNEL=="card*", SUBSYSTEM=="drm", SUBSYSTEMS=="pci", DRIVERS=="nvidia", SYMLINK+="dri/card-nvidia"
      ACTION=="change" KERNEL=="card*", SUBSYSTEM=="drm", SUBSYSTEMS=="pci", DRIVERS=="nouveau", SYMLINK+="dri/card-nvidia"
      ACTION=="change" KERNEL=="card*", SUBSYSTEM=="drm", SUBSYSTEMS=="platform", DRIVERS=="panthor", SYMLINK+="dri/card-mali"
    '';
  };

  hardware = {
    graphics = {
      enable = true;
    };
  };

  home-manager = {
    users.excalibur =
      {
        lib,
        pkgs,
        osConfig,
        ...
      }:
      {
        services = {
          arrpc.enable = true;
          easyeffects = {
            enable = true;
            preset.input = "default";
            extraPresets.default.input = {
              blocklist = [ ];
              plugins_order = [ "deepfilternet#0" ];
              "deepfilternet#0" = {
                attenuation-limit = 100.0;
                min-processing-buffer = 0;
                min-processing-threshold = -10.0;
                max-erb-processing-threshold = 30.0;
                max-df-processing-threshold = 20.0;
                post-filter-beta = 0.02;
              };
            };
          };
          remmina.enable = true;
        };
        programs = {
          bun.enable = true;
          chromium.enable = true;
          dbeaver.enable = true;
          discord = {
            enable = true;
            settings = {
              SKIP_HOST_UPDATE = true;
              SKIP_MODULE_UPDATE = true;
              SKIP_UPDATE_CHECK = true;
            };
          };
          distrobox.enable = true;
          element-desktop.enable = true;
          gh = {
            enable = true;
          };
          jq.enable = true;
          libreoffice.enable = true;
          lutris = {
            enable = (pkgs.stdenv.hostPlatform.system == "x86_64-linux");
            protonPackages = with pkgs; [
              proton-ge-bin
              dwproton-bin
            ];
            steamPackage = osConfig.programs.steam.package;
            extraPackages = with pkgs; [
              mangohud
              protontricks
              winetricks
              gamescope-wsi
              gamemode
              umu-launcher
            ];
          };
          wofi.enable = true;
        };
        home.pointerCursor = {
          enable = true;
          name = "phinger-cursors-light";
          package = pkgs.phinger-cursors;
        };
        i18n = {
          inputMethod = {
            enable = true;
            type = "fcitx5";
            fcitx5 = {
              addons =
                with pkgs;
                with qt6Packages;
                [
                  fcitx5-gtk
                  fcitx5-chinese-addons
                  fcitx5-qt
                ];
              ignoreUserConfig = true;
              settings = {
                addons = {
                  chttrans = {
                    globalSection = {
                      Hotkey = "";
                    };
                  };
                  pinyin = {
                    globalSection = {
                      CloudPinyinEnabled = "True";
                      CloudPinyinIndex = 5;
                      PageSize = 5;
                    };
                  };
                };
                globalOptions = {
                  "Hotkey/AltTriggerKeys" = {
                    "0" = "Shift_L";
                    "1" = "Shift_R";
                  };
                };
                inputMethod = {
                  GroupOrder = {
                    "0" = "Default";
                  };
                  "Groups/0" = {
                    "Default Layout" = "us";
                    DefaultIM = "pinyin";
                    Name = "Default";
                  };
                  "Groups/0/Items/0" = {
                    Name = "keyboard-us";
                  };
                  "Groups/0/Items/1" = {
                    Name = "pinyin";
                  };
                };
              };
              waylandFrontend = true;
            };
          };
        };
        xdg = {
          # The NixOS nm-applet unit starts the applet for the graphical session.
          configFile."autostart/nm-applet.desktop".text = ''
            [Desktop Entry]
            Type=Application
            Name=NetworkManager Applet
            Hidden=true
          '';
          portal = {
            enable = true;
            xdgOpenUsePortal = true;
            config = {
              common = {
                default = [
                  "hyprland"
                  "gtk"
                ];
              };
            };
            extraPortals = [
              pkgs.xdg-desktop-portal-gtk
              pkgs.kdePackages.xdg-desktop-portal-kde
            ];
          };
          mime.enable = true;
          mimeApps = {
            enable = true;
            associations.added = {
              "application/json" = [ "code.desktop" ];
              "application/vnd.ms-excel.sheet.macroEnabled.12" = [ "calc.desktop" ];
              "application/x-shellscript" = [ "code.desktop" ];
              "audio/vnd.wave" = [ "vlc.desktop" ];
              "video/mpeg" = [ "vlc.desktop" ];
              "x-scheme-handler/net.thunderbird" = [ "thunderbird.desktop" ];
              "x-scheme-handler/tg" = [ "org.telegram.desktop.desktop" ];
              "x-scheme-handler/tonsite" = [ "org.telegram.desktop.desktop" ];
            };
            defaultApplications = {
              # find /run/current-system/sw/share/applications/ -name "**"
              # More folders are available under $XDG_DATA_DIRS
              "application/json" = [ "code.desktop" ];
              "application/pdf" = [ "chromium-browser.desktop" ];
              "application/rss+xml" = [ "thunderbird.desktop" ];
              "application/vnd.ms-excel.sheet.macroEnabled.12" = [ "calc.desktop" ];
              "application/vnd.openxmlformats-officedocument.wordprocessingml.document" = [ "writer.desktop" ];
              "application/x-extension-ics" = [ "thunderbird.desktop" ];
              "application/x-extension-rss" = [ "thunderbird.desktop" ];
              "audio/vnd.wave" = [ "vlc.desktop" ];
              "image/bmp" = [ "org.nomacs.ImageLounge.desktop" ];
              "image/gif" = [ "org.nomacs.ImageLounge.desktop" ];
              "image/jpeg" = [ "org.nomacs.ImageLounge.desktop" ];
              "image/png" = [ "org.nomacs.ImageLounge.desktop" ];
              "image/svg+xml" = [ "org.nomacs.ImageLounge.desktop" ];
              "image/webp" = [ "org.nomacs.ImageLounge.desktop" ];
              "inode/directory" = [ "org.kde.dolphin" ];
              "message/rfc822" = [ "thunderbird.desktop" ];
              "model/step" = [ "org.freecad.FreeCAD.desktop" ];
              "text/calendar" = [ "thunderbird.desktop" ];
              "text/html" = [ "firefox.desktop" ];
              "text/plain" = [ "code.desktop" ];
              "video/mp4" = [ "vlc.desktop" ];
              "video/mpeg" = [ "vlc.desktop" ];
              "video/x-matroska" = [ "vlc.desktop" ];
              "x-scheme-handler/about" = [ "firefox.desktop" ];
              "x-scheme-handler/baiduyunguanjia" = [ "baidunetdisk.desktop" ];
              "x-scheme-handler/feed" = [ "thunderbird.desktop" ];
              "x-scheme-handler/http" = [ "firefox.desktop" ];
              "x-scheme-handler/https" = [ "firefox.desktop" ];
              "x-scheme-handler/mailto" = [ "thunderbird.desktop" ];
              "x-scheme-handler/mid" = [ "thunderbird.desktop" ];
              "x-scheme-handler/msteams" = [ "teams-for-linux.desktop" ];
              "x-scheme-handler/net.thunderbird" = [ "thunderbird.desktop" ];
              "x-scheme-handler/news" = [ "thunderbird.desktop" ];
              "x-scheme-handler/nntp" = [ "thunderbird.desktop" ];
              "x-scheme-handler/snews" = [ "thunderbird.desktop" ];
              "x-scheme-handler/tg" = [ "org.telegram.desktop.desktop" ];
              "x-scheme-handler/tonsite" = [ "org.telegram.desktop.desktop" ];
              "x-scheme-handler/unknown" = [ "firefox.desktop" ];
              "x-scheme-handler/webcal" = [ "thunderbird.desktop" ];
              "x-scheme-handler/webcals" = [ "thunderbird.desktop" ];
            };
          };
        };
      };
  };
}
