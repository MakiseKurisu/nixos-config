{
  config,
  lib,
  pkgs,
  inputs,
  ...
}:

{
  home-manager.users.excalibur =
    { pkgs, ... }:
    {
      wayland.windowManager.hyprland = {
        extraConfig = ''
          hl.on("hyprland.start", function()
            hl.exec_cmd("discord --start-minimized", { workspace = "1 silent" })
            hl.exec_cmd("bytedance-feishu", { workspace = "11 silent" })
            hl.exec_cmd("thunderbird", { workspace = "12 silent" })
            hl.exec_cmd("element-desktop", { workspace = "14 silent" })
            hl.exec_cmd("teams-for-linux", { workspace = "15 silent" })
            hl.exec_cmd("dingtalk", { workspace = "16 silent" })
            hl.exec_cmd("qq", { workspace = "17 silent" })
            hl.exec_cmd("wechat", { workspace = "18 silent" })
            hl.exec_cmd("wxwork", { workspace = "18 silent" })
            hl.exec_cmd("steam", { workspace = "19 silent" })
          end)
        '';
      };
    };
}
