{
  config,
  lib,
  pkgs,
  inputs,
  ...
}:

{
  security.pam.services.hyprlock = { };
  home-manager.users.excalibur =
    { pkgs, ... }@inputs':
    let
      inherit (lib.generators) mkLuaInline;
      toLua = lib.generators.toLua { };
      exec = cmd: mkLuaInline "hl.dsp.exec_cmd(${toLua cmd})";
    in
    {
      home.pointerCursor.hyprcursor = {
        enable = true;
        size = 32;
      };
      systemd.user = {
        services = {
          hyprlock = {
            Unit = {
              Description = "Hyprland's GPU-accelerated screen locking utility";

              # When lock.target is stopped, stops this too:
              PartOf = [ "lock.target" ];

              # Delay lock.target until this service is ready:
              Before = [ "lock.target" ];
            };
            Install = {
              WantedBy = [ "lock.target" ];
            };
            Service = {
              # systemd will consider this service started when hyprlock forks...
              Type = "forking";

              # ... and hyprlock will fork only after it has locked the screen.
              ExecStart = "${lib.getExe pkgs.hyprlock} --grace 10";

              # If hyprlock crashes, always restart it immediately:
              Restart = "on-failure";
              RestartSec = 0;
            };
          };
        };
      };
      programs = {
        hyprlock = {
          enable = true;
          settings = {
            general = {
              hide_cursor = true;
            };

            background = [
              {
                path = "~/.config/hypr/lockscreen.png";
                color = "rgba(160, 160, 160, 1.0)";
              }
            ];

            input-field = [
              {
                size = "250, 60";
                dots_size = 0.2;
                dots_spacing = 0.2;
                dots_center = true;
                font_color = "rgba(200, 200, 200, 1.0)";
                inner_color = "rgba(0, 0, 0, 0.5)";
                outer_color = "rgba(0, 0, 0, 0)";
                outline_thickness = 2;
                shadow_passes = 2;
                fade_on_empty = false;
                font_family = "JetBrains Mono Nerd Font Mono";
                hide_input = false;
                position = "0, -120";
                halign = "center";
                valign = "center";
              }
            ];

            label = [
              {
                text = "cmd[update:1000] echo $(date +%T)";
                color = "rgba(0, 0, 0, 0.6)";
                font_size = 120;
                font_family = "JetBrainsMono NFM ExtraBold,";
                position = "0, -300";
                halign = "center";
                valign = "top";
              }
              {
                text = "$USER";
                color = "rgba(255, 255, 255, 1.0)";
                font_size = 25;
                font_family = "JetBrains Mono Nerd Font Mono";
                position = "0, -40";
                halign = "center";
                valign = "center";
              }
              {
                text = "AUTHORIZED ACCESS ONLY";
                color = "rgba(255, 0, 0, 1.0)";
                font_size = 18;
                font_family = "JetBrains Mono Nerd Font Mono";
                position = "0, 0";
                halign = "center";
                valign = "bottom";
              }
            ];
          };
        };
      };
      services = {
        cliphist = {
          enable = true;
          allowImages = true;
          systemdTargets = [ "hyprland-session.target" ];
        };
        dunst = {
          enable = true;
          settings = {
            global = {
              follow = "mouse";
              origin = "top-center";
              offset = "(0, 50)";
              dmenu = "${lib.getExe inputs'.pkgs.tofi} --prompt-text dunst";
              browser = "${lib.getExe' inputs'.pkgs.xdg-utils "xdg-open"}";
            };
          };
        };
        hyprpaper = {
          enable = true;
          settings = {
            ipc = true;
            splash = false;

            wallpaper = [
              {
                monitor = "";
                path = "~/.config/hypr/wallpaper.jpg";
              }
            ];
          };
        };
        hyprpolkitagent.enable = true;
        hypridle = {
          enable = true;
          settings = {
            general = {
              after_sleep_cmd = "hyprctl dispatch dpms on";
            };

            listener = [
              {
                timeout = 600;
                on-timeout = "loginctl lock-session";
              }
              {
                timeout = 1800;
                on-timeout = "hyprctl dispatch dpms off";
                on-resume = "hyprctl dispatch dpms on";
              }
            ];
          };
        };
      };
      wayland.windowManager.hyprland = {
        configType = "lua";
        enable = true;
        package = pkgs.hyprland;
        portalPackage = pkgs.xdg-desktop-portal-hyprland;
        plugins = [
          # pkgs.hyprlandPlugins.hyprgrass
        ];
        systemd = {
          enable = true;
          enableXdgAutostart = true;
        };
        settings = {
          config = {
            ecosystem = {
              no_update_news = true;
            };
            input = {
              kb_layout = "us";
              numlock_by_default = true;
            };
            general = {
              gaps_in = 0;
              gaps_out = 0;
              resize_on_border = true;
              border_size = 1;
            };
            animations = {
              enabled = false;
            };
            dwindle = {
              smart_split = true;
            };
            misc = {
              vrr = 2;
              force_default_wallpaper = 2;
              allow_session_lock_restore = true;
              render_unfocused_fps = 30;
            };
          };
          env = [
            {
              _args = [
                "AQ_DRM_DEVICES"
                "/dev/dri/card-mali:/dev/dri/card-intel:/dev/dri/card-amd:/dev/dri/card-nvidia"
              ];
            }
          ];
          window_rule = [
            {
              match = {
                class = "^(.*)$";
                title = "^(.*)$";
              };
              idle_inhibit = "fullscreen";
            }
            {
              # Kitty can restore a maximized window from its cache.
              match.class = "^kitty$";
              suppress_event = "maximize";
            }
            {
              match = {
                class = "^(com-eteks-sweethome3d-SweetHome3DBootstrap)$";
                title = "^(win1)$";
              };
              no_focus = true;
            }
            {
              match = {
                class = "^(com\\.DreamSourceLab\\.www\\.)$";
                title = "^(DSView)$";
              };
              float = true;
            }
            {
              match = {
                class = "^(.*)$";
                title = "^(Open File)$";
              };
              float = true;
            }
            {
              match = {
                class = "^(.*)$";
                title = "^(Open Folder)$";
              };
              float = true;
            }
            {
              match = {
                class = "^(.*)$";
                title = "^(Picture)$";
              };
              float = true;
            }
            {
              match = {
                class = "^(\\.scrcpy-wrapped)$";
                title = "^(.*)$";
              };
              float = true;
            }
            {
              match = {
                class = "^(com\\.alibabainc\\.dingtalk)$";
                title = "^(com\\.alibabainc\\.dingtalk)$";
              };
              float = true;
            }
            {
              match = {
                class = "^(file-.*)$";
                title = "^(Export Image as .*)$";
              };
              float = true;
            }
            {
              match = {
                class = "^(file-.*)$";
                title = "^(Load .* Image)$";
              };
              float = true;
            }
            {
              match = {
                class = "^(heroic)$";
                title = "^(Heroic Games Launcher)$";
              };
              float = true;
            }
            {
              match = {
                class = "^(org\\.kde\\.kcalc)$";
                title = "^(KCalc)$";
              };
              float = true;
            }
            {
              match = {
                class = "^(thunderbird)$";
                title = "^(Authentication Required - Mozilla Thunderbird)$";
              };
              float = true;
            }
            {
              match = {
                class = "^(thunderbird)$";
                title = "^(Write\\: .*)$";
              };
              float = true;
            }
            {
              match = {
                class = "^(thunderbird)$";
                title = "^(Calendar Reminders)$";
              };
              float = true;
            }
            {
              match = {
                class = "^(thunderbird)$";
                title = "^(Edit Item)$";
              };
              float = true;
            }
            {
              match = {
                class = "^(\\.virt-manager-wrapped)$";
                title = "^(.* on QEMU/KVM)$";
              };
              float = true;
            }
            {
              match = {
                class = "^(Bytedance-feishu)$";
                title = "^()$";
              };
              float = true;
            }
            {
              match = {
                class = "^(org\\.gnome\\.Calculator)$";
                title = "^(Calculator)$";
              };
              float = true;
            }
            {
              match = {
                class = "^(nwg-displays)$";
                title = "^(nwg-displays)$";
              };
              float = true;
            }
            {
              match = {
                class = "^(net\\.lutris\\.Lutris)$";
                title = "^(Select an EXE or MSI file)$";
              };
              float = true;
            }
            {
              match = {
                class = "^(zenity)$";
                title = "^(.*)$";
              };
              float = true;
            }
            {
              match = {
                class = "^(battle\\.net\\.exe)$";
                title = "^(Battle\\.net.*)$";
              };
              float = true;
            }
            {
              match = {
                class = "^(steam_app_default)$";
                title = "^(Heroesprofile\\.com Uploader v.*)$";
              };
              float = true;
            }
            {
              match = {
                class = "^(heroesprofile\\.uploader\\.exe)$";
                title = "^(Heroesprofile\\.com Uploader v.*)$";
              };
              float = true;
            }
            {
              match = {
                class = "^(xdg-desktop-portal-gtk)$";
                title = "^(.*)$";
              };
              float = true;
            }
            {
              match = {
                class = "^(steam)$";
                title = "^(.*)$";
              };
              float = true;
            }
            {
              match = {
                class = "^(stove\\.exe)$";
                title = "^(STOVE)$";
              };
              float = true;
            }
            {
              match = {
                class = "^(Pinentry)$";
                title = "^(.*)$";
              };
              stay_focused = true;
            }
            {
              match = {
                class = "^(heroesofthestorm_x64\\.exe)$";
                title = "^(Heroes of the Storm)$";
              };
              stay_focused = true;
            }
            {
              match = {
                class = "^(steam_app_default)$";
                title = "^(Heroes of the Storm)$";
              };
              stay_focused = true;
            }
            {
              match = {
                class = "^(Waydroid)$";
                title = "^(Waydroid)$";
              };
              fullscreen = true;
            }
            {
              match = {
                class = "^(heroesofthestorm_x64\\.exe)$";
                title = "^(Heroes of the Storm)$";
              };
              fullscreen = true;
            }
            {
              match = {
                class = "^(steam_app_default)$";
                title = "^(Heroes of the Storm)$";
              };
              fullscreen = true;
            }
            {
              match = {
                class = "^(steam_app_0)$";
                title = "^(二重螺旋  )$";
              };
              workspace = "1 silent";
            }
            {
              match = {
                class = "^(steam_app_0)$";
                title = "^(MainWnd)$";
              };
              workspace = "1 silent";
            }
            {
              match = {
                class = "^(steam_app_0)$";
                title = "^(Endfield)$";
              };
              workspace = "1 silent";
            }
            {
              match = {
                class = "^(heroesofthestorm_x64\\.exe)$";
                title = "^(Heroes of the Storm)$";
              };
              workspace = "1 silent";
            }
            {
              match = {
                class = "^(steam_app_default)$";
                title = "^(Heroes of the Storm)$";
              };
              workspace = "1 silent";
            }
            {
              match = {
                class = "^(steam_app_default)$";
                title = "^(异环  )$";
              };
              workspace = "1 silent";
            }
            {
              match = {
                class = "^(battle\\.net\\.exe)$";
                title = "^(Battle\\.net)$";
              };
              workspace = "3 silent";
            }
            {
              match = {
                class = "^(steam_app_default)$";
                title = "^(Battle\\.net)$";
              };
              workspace = "3 silent";
            }
            {
              match = {
                class = "^(battle\\.net\\.exe)$";
                title = "^(Battle\\.net Login)$";
              };
              workspace = "3 silent";
            }
            {
              match = {
                class = "^(steam_app_default)$";
                title = "^(Battle\\.net Login)$";
              };
              workspace = "3 silent";
            }
            {
              match = {
                class = "^(ssr-stove-shield\\.exe)$";
                title = "^(Chaos Zero Nightmare)$";
              };
              workspace = "3 silent";
            }
            {
              match = {
                class = "^(steam_app_default)$";
                title = "^(Chaos Zero Nightmare)$";
              };
              workspace = "3 silent";
            }
            {
              match = {
                class = "^(stove\\.exe)$";
                title = "^(STOVE)$";
              };
              workspace = "3 silent";
            }
            {
              match = {
                class = "^(steam_app_default)$";
                title = "^(STOVE)$";
              };
              workspace = "3 silent";
            }
            {
              match = {
                class = "^(steam_app_0)$";
                title = "^(鹰角启动器)$";
              };
              workspace = "3 silent";
            }
            {
              match = {
                class = "^(steam_app_0)$";
                title = "^(更新程序)$";
              };
              workspace = "3 silent";
            }
            {
              match = {
                class = "^(steam_app_0)$";
                title = "^(Dialog - 鹰角启动器)$";
              };
              workspace = "3 silent";
            }
            {
              match = {
                class = "^(steam_app_default)$";
                title = "^(异环启动器)$";
              };
              workspace = "3 silent";
            }
            {
              match = {
                class = "^(steam_app_default)$";
                title = "^(异环启动器 更新)$";
              };
              workspace = "3 silent";
            }
            {
              match = {
                class = "^(ssr-stove-shield\\.exe)$";
                title = "^(Chaos Zero Nightmare)$";
              };
              render_unfocused = true;
            }
            {
              match = {
                class = "^(steam_app_default)$";
                title = "^(Chaos Zero Nightmare)$";
              };
              render_unfocused = true;
            }
            {
              match = {
                class = "^(steam_app_0)$";
                title = "^(二重螺旋  )$";
              };
              render_unfocused = true;
            }
            {
              match = {
                class = "^(steam_app_default)$";
                title = "^(异环  )$";
              };
              render_unfocused = true;
            }
            {
              match = {
                class = "^(battle\\.net\\.exe)$";
                title = "^(Battle\\.net - Chats and Groups)$";
              };
              workspace = "4 silent";
            }
            {
              match = {
                class = "^(steam_app_default)$";
                title = "^(Battle\\.net - Chats and Groups)$";
              };
              workspace = "4 silent";
            }
            {
              match = {
                class = "^(com\\.alibabainc\\.dingtalk)$";
                title = "^(升级提醒)$";
              };
              workspace = "10 silent";
            }
            {
              match = {
                class = "^(explorer\\.exe)$";
                title = "^()$";
              };
              workspace = "10 silent";
            }
            {
              match = {
                class = "^(explorer\\.exe)$";
                title = "^(Wine System Tray)$";
              };
              workspace = "10 silent";
            }
            {
              match = {
                class = "^(steam_app_0)$";
                title = "^()$";
              };
              workspace = "10 silent";
            }
            {
              match = {
                class = "^(steam_app_0)$";
                title = "^(TransparentWind)$";
              };
              workspace = "10 silent";
            }
            {
              match = {
                class = "^(steam_app_0)$";
                title = "^(FloatingStripWnd)$";
              };
              workspace = "10 silent";
            }
            {
              match = {
                class = "^(steam_app_default)$";
                title = "^(Heroesprofile\\.com Uploader v.*)$";
              };
              workspace = "10 silent";
            }
            {
              match = {
                class = "^(heroesprofile\\.uploader\\.exe)$";
                title = "^(Heroesprofile\\.com Uploader v.*)$";
              };
              workspace = "10 silent";
            }
            {
              match = {
                class = "^(steam_app_0)$";
                title = "^(Form)$";
              };
              workspace = "10 silent";
            }
            {
              match = {
                class = "^(flutterplugins\\.exe)$";
                title = "^()$";
              };
              workspace = "10 silent";
            }
            {
              match = {
                class = "^(wemail\\.exe)$";
                title = "^(WeMail)$";
              };
              workspace = "10 silent";
            }
            {
              match = {
                class = "^(wxwork\\.exe)$";
                title = "^()$";
              };
              workspace = "10 silent";
            }
            {
              match = {
                class = "^(.*)$";
                title = "^(Feishu)$";
              };
              workspace = "11 silent";
            }
            {
              match = {
                class = "^(Waydroid)$";
                title = "^(Waydroid)$";
              };
              workspace = "13 silent";
            }
            {
              match = {
                class = "^(com\\.alibabainc\\.dingtalk)$";
                title = "^(钉钉)$";
              };
              workspace = "16 silent";
            }
            {
              match = {
                class = "^(QQ)$";
                title = "^(QQ)$";
              };
              workspace = "17 silent";
            }
            {
              match = {
                class = "^(wechat)$";
                title = "^(Weixin)$";
              };
              workspace = "18 silent";
            }
            {
              match = {
                class = "^(wechat)$";
                title = "^(微信)$";
              };
              workspace = "18 silent";
            }
            {
              match = {
                class = "^(wxwork\\.exe)$";
                title = "^(企业微信)$";
              };
              workspace = "18 silent";
            }
            {
              match = {
                class = "^(steam)$";
                title = "^(Sign in to Steam)$";
              };
              workspace = "19 silent";
            }
            {
              match = {
                class = "^(steam)$";
                title = "^(Special Offers)$";
              };
              workspace = "19 silent";
            }
            {
              match = {
                class = "^(steam)$";
                title = "^(Steam)$";
              };
              workspace = "19 silent";
            }
            {
              match = {
                class = "^()$";
                title = "^(Steam)$";
              };
              workspace = "19 silent";
            }
          ];
          bind = [
            {
              _args = [
                "SUPER + Q"
                (exec "kitty")
              ];
            }
            {
              _args = [
                "SUPER + C"
                (mkLuaInline "hl.dsp.window.close()")
              ];
            }
            {
              _args = [
                "SUPER + M"
                (mkLuaInline "hl.dsp.exit()")
              ];
            }
            {
              _args = [
                "SUPER + E"
                (exec "dolphin")
              ];
            }
            {
              _args = [
                "SUPER + F"
                (mkLuaInline "hl.dsp.window.fullscreen()")
              ];
            }
            {
              _args = [
                "SUPER + V"
                (mkLuaInline "hl.dsp.window.float()")
              ];
            }
            {
              _args = [
                "SUPER + R"
                (exec "nwg-drawer -i breeze -term kitty -nofs")
              ];
            }
            {
              _args = [
                "SUPER + P"
                (mkLuaInline "hl.dsp.window.pseudo()")
              ];
            }
            {
              _args = [
                "SUPER + L"
                (exec "loginctl lock-session")
              ];
            }
            {
              _args = [
                "SUPER + SHIFT + V"
                (exec "cliphist list | wofi --dmenu | cliphist decode | wl-copy")
              ];
            }
            {
              _args = [
                "SUPER + SHIFT + S"
                (exec "grim -g \"$(slurp)\" - | wl-copy")
              ];
            }
            {
              _args = [
                "SUPER + left"
                (mkLuaInline "hl.dsp.focus({ direction = \"left\" })")
              ];
            }
            {
              _args = [
                "SUPER + right"
                (mkLuaInline "hl.dsp.focus({ direction = \"right\" })")
              ];
            }
            {
              _args = [
                "SUPER + up"
                (mkLuaInline "hl.dsp.focus({ direction = \"up\" })")
              ];
            }
            {
              _args = [
                "SUPER + down"
                (mkLuaInline "hl.dsp.focus({ direction = \"down\" })")
              ];
            }
            {
              _args = [
                "SUPER + SHIFT + left"
                (mkLuaInline "hl.dsp.window.move({ direction = \"left\" })")
              ];
            }
            {
              _args = [
                "SUPER + SHIFT + right"
                (mkLuaInline "hl.dsp.window.move({ direction = \"right\" })")
              ];
            }
            {
              _args = [
                "SUPER + SHIFT + up"
                (mkLuaInline "hl.dsp.window.move({ direction = \"up\" })")
              ];
            }
            {
              _args = [
                "SUPER + SHIFT + down"
                (mkLuaInline "hl.dsp.window.move({ direction = \"down\" })")
              ];
            }
            {
              _args = [
                "SUPER + SHIFT + left"
                (mkLuaInline "hl.dsp.layout(\"togglesplit\")")
              ];
            }
            {
              _args = [
                "SUPER + SHIFT + right"
                (mkLuaInline "hl.dsp.layout(\"togglesplit\")")
              ];
            }
            {
              _args = [
                "SUPER + SHIFT + up"
                (mkLuaInline "hl.dsp.layout(\"togglesplit\")")
              ];
            }
            {
              _args = [
                "SUPER + SHIFT + down"
                (mkLuaInline "hl.dsp.layout(\"togglesplit\")")
              ];
            }
            {
              _args = [
                "SUPER + 1"
                (mkLuaInline "hl.dsp.focus({ workspace = 1 })")
              ];
            }
            {
              _args = [
                "SUPER + 2"
                (mkLuaInline "hl.dsp.focus({ workspace = 2 })")
              ];
            }
            {
              _args = [
                "SUPER + 3"
                (mkLuaInline "hl.dsp.focus({ workspace = 3 })")
              ];
            }
            {
              _args = [
                "SUPER + 4"
                (mkLuaInline "hl.dsp.focus({ workspace = 4 })")
              ];
            }
            {
              _args = [
                "SUPER + 5"
                (mkLuaInline "hl.dsp.focus({ workspace = 5 })")
              ];
            }
            {
              _args = [
                "SUPER + 6"
                (mkLuaInline "hl.dsp.focus({ workspace = 6 })")
              ];
            }
            {
              _args = [
                "SUPER + 7"
                (mkLuaInline "hl.dsp.focus({ workspace = 7 })")
              ];
            }
            {
              _args = [
                "SUPER + 8"
                (mkLuaInline "hl.dsp.focus({ workspace = 8 })")
              ];
            }
            {
              _args = [
                "SUPER + 9"
                (mkLuaInline "hl.dsp.focus({ workspace = 9 })")
              ];
            }
            {
              _args = [
                "SUPER + 0"
                (mkLuaInline "hl.dsp.focus({ workspace = 10 })")
              ];
            }
            {
              _args = [
                "SUPER + kp_end"
                (mkLuaInline "hl.dsp.focus({ workspace = 11 })")
              ];
            }
            {
              _args = [
                "SUPER + kp_down"
                (mkLuaInline "hl.dsp.focus({ workspace = 12 })")
              ];
            }
            {
              _args = [
                "SUPER + kp_next"
                (mkLuaInline "hl.dsp.focus({ workspace = 13 })")
              ];
            }
            {
              _args = [
                "SUPER + kp_left"
                (mkLuaInline "hl.dsp.focus({ workspace = 14 })")
              ];
            }
            {
              _args = [
                "SUPER + kp_begin"
                (mkLuaInline "hl.dsp.focus({ workspace = 15 })")
              ];
            }
            {
              _args = [
                "SUPER + kp_right"
                (mkLuaInline "hl.dsp.focus({ workspace = 16 })")
              ];
            }
            {
              _args = [
                "SUPER + kp_home"
                (mkLuaInline "hl.dsp.focus({ workspace = 17 })")
              ];
            }
            {
              _args = [
                "SUPER + kp_up"
                (mkLuaInline "hl.dsp.focus({ workspace = 18 })")
              ];
            }
            {
              _args = [
                "SUPER + kp_prior"
                (mkLuaInline "hl.dsp.focus({ workspace = 19 })")
              ];
            }
            {
              _args = [
                "SUPER + kp_insert"
                (mkLuaInline "hl.dsp.focus({ workspace = 20 })")
              ];
            }
            {
              _args = [
                "SUPER + SHIFT + 1"
                (mkLuaInline "hl.dsp.window.move({ workspace = 1, follow = false })")
              ];
            }
            {
              _args = [
                "SUPER + SHIFT + 2"
                (mkLuaInline "hl.dsp.window.move({ workspace = 2, follow = false })")
              ];
            }
            {
              _args = [
                "SUPER + SHIFT + 3"
                (mkLuaInline "hl.dsp.window.move({ workspace = 3, follow = false })")
              ];
            }
            {
              _args = [
                "SUPER + SHIFT + 4"
                (mkLuaInline "hl.dsp.window.move({ workspace = 4, follow = false })")
              ];
            }
            {
              _args = [
                "SUPER + SHIFT + 5"
                (mkLuaInline "hl.dsp.window.move({ workspace = 5, follow = false })")
              ];
            }
            {
              _args = [
                "SUPER + SHIFT + 6"
                (mkLuaInline "hl.dsp.window.move({ workspace = 6, follow = false })")
              ];
            }
            {
              _args = [
                "SUPER + SHIFT + 7"
                (mkLuaInline "hl.dsp.window.move({ workspace = 7, follow = false })")
              ];
            }
            {
              _args = [
                "SUPER + SHIFT + 8"
                (mkLuaInline "hl.dsp.window.move({ workspace = 8, follow = false })")
              ];
            }
            {
              _args = [
                "SUPER + SHIFT + 9"
                (mkLuaInline "hl.dsp.window.move({ workspace = 9, follow = false })")
              ];
            }
            {
              _args = [
                "SUPER + SHIFT + 0"
                (mkLuaInline "hl.dsp.window.move({ workspace = 10, follow = false })")
              ];
            }
            {
              _args = [
                "SUPER + SHIFT + kp_end"
                (mkLuaInline "hl.dsp.window.move({ workspace = 11, follow = false })")
              ];
            }
            {
              _args = [
                "SUPER + SHIFT + kp_down"
                (mkLuaInline "hl.dsp.window.move({ workspace = 12, follow = false })")
              ];
            }
            {
              _args = [
                "SUPER + SHIFT + kp_next"
                (mkLuaInline "hl.dsp.window.move({ workspace = 13, follow = false })")
              ];
            }
            {
              _args = [
                "SUPER + SHIFT + kp_left"
                (mkLuaInline "hl.dsp.window.move({ workspace = 14, follow = false })")
              ];
            }
            {
              _args = [
                "SUPER + SHIFT + kp_begin"
                (mkLuaInline "hl.dsp.window.move({ workspace = 15, follow = false })")
              ];
            }
            {
              _args = [
                "SUPER + SHIFT + kp_right"
                (mkLuaInline "hl.dsp.window.move({ workspace = 16, follow = false })")
              ];
            }
            {
              _args = [
                "SUPER + SHIFT + kp_home"
                (mkLuaInline "hl.dsp.window.move({ workspace = 17, follow = false })")
              ];
            }
            {
              _args = [
                "SUPER + SHIFT + kp_up"
                (mkLuaInline "hl.dsp.window.move({ workspace = 18, follow = false })")
              ];
            }
            {
              _args = [
                "SUPER + SHIFT + kp_prior"
                (mkLuaInline "hl.dsp.window.move({ workspace = 19, follow = false })")
              ];
            }
            {
              _args = [
                "SUPER + SHIFT + kp_insert"
                (mkLuaInline "hl.dsp.window.move({ workspace = 20, follow = false })")
              ];
            }
            {
              _args = [
                "SUPER + prior"
                (mkLuaInline "hl.dsp.focus({ workspace = \"e-1\" })")
              ];
            }
            {
              _args = [
                "SUPER + next"
                (mkLuaInline "hl.dsp.focus({ workspace = \"e+1\" })")
              ];
            }
            {
              _args = [
                "SUPER + SHIFT + prior"
                (mkLuaInline "hl.dsp.window.move({ workspace = \"e-1\" })")
              ];
            }
            {
              _args = [
                "SUPER + SHIFT + next"
                (mkLuaInline "hl.dsp.window.move({ workspace = \"e+1\" })")
              ];
            }
            {
              _args = [
                "SUPER + mouse_down"
                (mkLuaInline "hl.dsp.focus({ workspace = \"e+1\" })")
              ];
            }
            {
              _args = [
                "SUPER + mouse_up"
                (mkLuaInline "hl.dsp.focus({ workspace = \"e-1\" })")
              ];
            }
            {
              _args = [
                "SUPER + SHIFT + mouse_down"
                (mkLuaInline "hl.dsp.window.move({ workspace = \"e+1\" })")
              ];
            }
            {
              _args = [
                "SUPER + SHIFT + mouse_up"
                (mkLuaInline "hl.dsp.window.move({ workspace = \"e-1\" })")
              ];
            }
            {
              _args = [
                "XF86Search"
                (exec "fsearch")
              ];
            }
            {
              _args = [
                "XF86Display"
                (exec "nwg-displays --num_ws 30")
              ];
            }
            {
              _args = [
                "XF86Calculator"
                (exec "kcalc")
              ];
            }
            {
              _args = [
                "XF86FullScreen"
                (mkLuaInline "hl.dsp.window.fullscreen()")
              ];
            }
            {
              _args = [
                "XF86HomePage"
                (exec "firefox")
              ];
            }
            {
              _args = [
                "SUPER + ALT + space"
                (exec "pkill -SIGUSR1 waybar")
              ];
            }
            {
              _args = [
                "Print"
                (exec "grim -o \"$(hyprctl activeworkspace -j | jq -r '.monitor')\" - | wl-copy")
              ];
            }
            {
              _args = [
                "SUPER + CTRL + right"
                (mkLuaInline "hl.dsp.window.resize({ x = 10, y = 0, relative = true })")
                { repeating = true; }
              ];
            }
            {
              _args = [
                "SUPER + CTRL + left"
                (mkLuaInline "hl.dsp.window.resize({ x = -10, y = 0, relative = true })")
                { repeating = true; }
              ];
            }
            {
              _args = [
                "SUPER + CTRL + up"
                (mkLuaInline "hl.dsp.window.resize({ x = 0, y = -10, relative = true })")
                { repeating = true; }
              ];
            }
            {
              _args = [
                "SUPER + CTRL + down"
                (mkLuaInline "hl.dsp.window.resize({ x = 0, y = 10, relative = true })")
                { repeating = true; }
              ];
            }
            {
              _args = [
                "SUPER + mouse:272"
                (mkLuaInline "hl.dsp.window.drag()")
                { mouse = true; }
              ];
            }
            {
              _args = [
                "SUPER + Control_L"
                (mkLuaInline "hl.dsp.window.drag()")
                { mouse = true; }
              ];
            }
            {
              _args = [
                "SUPER + mouse:273"
                (mkLuaInline "hl.dsp.window.resize()")
                { mouse = true; }
              ];
            }
            {
              _args = [
                "SUPER + ALT_L"
                (mkLuaInline "hl.dsp.window.resize()")
                { mouse = true; }
              ];
            }
            {
              _args = [
                "XF86AudioMute"
                (exec "wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle && notify-send \"$(wpctl get-volume @DEFAULT_AUDIO_SINK@)\"")
                { locked = true; }
              ];
            }
            {
              _args = [
                "XF86AudioLowerVolume"
                (exec "wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%- && notify-send \"$(wpctl get-volume @DEFAULT_AUDIO_SINK@)\"")
                { locked = true; }
              ];
            }
            {
              _args = [
                "XF86AudioRaiseVolume"
                (exec "wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%+ && notify-send \"$(wpctl get-volume @DEFAULT_AUDIO_SINK@)\"")
                { locked = true; }
              ];
            }
            {
              _args = [
                "XF86AudioMicMute"
                (exec "wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle && notify-send \"$(wpctl get-volume @DEFAULT_AUDIO_SOURCE@)\"")
                { locked = true; }
              ];
            }
            {
              _args = [
                "XF86AudioPlay"
                (exec "playerctl play-pause")
                { locked = true; }
              ];
            }
            {
              _args = [
                "XF86AudioStop"
                (exec "playerctl stop")
                { locked = true; }
              ];
            }
            {
              _args = [
                "XF86AudioNext"
                (exec "playerctl next")
                { locked = true; }
              ];
            }
            {
              _args = [
                "XF86AudioPrev"
                (exec "playerctl previous")
                { locked = true; }
              ];
            }
            {
              _args = [
                "XF86MonBrightnessDown"
                (exec "brightnessctl set 5%-")
                {
                  locked = true;
                  repeating = true;
                }
              ];
            }
            {
              _args = [
                "XF86MonBrightnessUp"
                (exec "brightnessctl set 5%+")
                {
                  locked = true;
                  repeating = true;
                }
              ];
            }
          ];
        };
        extraConfig = ''
          -- Autostart.
          hl.on("hyprland.start", function()
            hl.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%+ && wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-")
            hl.exec_cmd("firefox", { workspace = "2 silent" })
          end)

          -- Monitors and workspaces are generated by nwg-displays.
          require("monitors")
          pcall(require, "workspaces")

          -- Hyprgrass touch gestures.
          -- hl.plugin.hyprgrass.bind({
          --   pattern = { kind = "tap", fingers = 3 },
          --   action = hl.dsp.send_shortcut({ mods = "", key = "mouse:274" }),
          -- })
          -- hl.plugin.hyprgrass.bind({
          --   pattern = { kind = "swipe", fingers = 3, direction = "left" },
          --   action = hl.dsp.send_shortcut({ mods = "", key = "mouse:275" }),
          -- })
          -- hl.plugin.hyprgrass.bind({
          --   pattern = { kind = "swipe", fingers = 3, direction = "right" },
          --   action = hl.dsp.send_shortcut({ mods = "", key = "mouse:276" }),
          -- })
        '';
      };
    };
}
