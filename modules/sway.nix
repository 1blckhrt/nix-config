{
  pkgs,
  lib,
  config,
  ...
}:
let
  cfg = config.modules.sway;
  theme = config.theme;
in
{
  options.modules.sway = {
    enable = lib.mkEnableOption "sway";
  };
  config = lib.mkIf cfg.enable {
    home.packages = builtins.attrValues {
      inherit (pkgs)
        swappy
        grim
        slurp
        wl-clipboard
        i3status-rust
        ;
    };
    services = {
      avizo.enable = true;
      kanshi = {
        enable = true;
        systemdTarget = "sway-session.target";
        settings = [
          {
            profile.name = "laptop-screen";
            profile.outputs = [
              {
                criteria = "eDP-1";
                status = "enable";
              }
            ];
          }
          {
            profile.name = "pc";
            profile.outputs = [
              {
                criteria = "Acer Technologies SA243Y P1 46180133B5W01";
                mode = "1920x1080@144Hz";
                position = "0,0";
                status = "enable";
              }
              {
                criteria = "Sceptre Tech Inc Sceptre F24 0000000000001";
                mode = "1920x1080@60Hz";
                position = "1920,0";
                status = "enable";
              }
            ];
          }
        ];
      };
      cliphist = {
        enable = true;
        allowImages = true;
        systemdTargets = [ "sway-session.target" ];
      };
      swaync.enable = true;
      autotiling = {
        enable = true;
        systemdTarget = "sway-session.target";
      };
    };
    xdg = {
      configFile = {
        "background".source = theme.wallpaper;
        "i3status-rust/config.toml".text = builtins.readFile ../dotfiles/i3status-rs/config.toml + ''

          [theme.overrides]
          separator = ""
        '';
      };
      portal = {
        enable = true;
        extraPortals = [
          pkgs.xdg-desktop-portal-wlr
          pkgs.xdg-desktop-portal-gtk
        ];
        config.sway = {
          default = [
            "wlr"
            "gtk"
          ];
          "org.freedesktop.impl.portal.Screencast" = "wlr";
          "org.freedesktop.impl.portal.Screenshot" = "wlr";
        };
      };
    };
    programs.fuzzel = {
      enable = true;
      settings = {
        main = {
          include = "${../dotfiles/fuzzel/config.ini}";
          font = "JetBrainsMono Nerd Font:size=12";
        };
        colors = {
          background = "${theme.base00}ff";
          text = "${theme.base05}ff";
          match = "${theme.base0C}ff";
          selection = "${theme.base01}ff";
          selection-text = "${theme.base07}ff";
          border = "${theme.base0D}ff";
        };
      };
    };
    wayland.windowManager.sway = {
      enable = true;
      package = pkgs.swayfx;
      systemd.enable = true;
      wrapperFeatures.gtk = true;
      extraOptions = [ "--unsupported-gpu" ];
      checkConfig = false;
      config = null;
      extraConfig = ''
        include ${../dotfiles/sway/sway.conf}

        font pango:JetBrainsMono Nerd Font 12
        output * bg ${theme.wallpaper} fill

        client.focused          ${theme.base0B} ${theme.base0B} ${theme.base00} ${theme.base0B} ${theme.base0B}
        client.focused_inactive ${theme.base03} ${theme.base01} ${theme.base05} ${theme.base03} ${theme.base03}
        client.unfocused        ${theme.base00} ${theme.base00} ${theme.base03} ${theme.base00} ${theme.base00}
        client.urgent           ${theme.base08} ${theme.base08} ${theme.base00} ${theme.base08} ${theme.base08}

        bar bar-0 {
          font pango:JetBrainsMono Nerd Font 12
          colors {
            background #${theme.base00}
            statusline #${theme.base05}
            focused_workspace #${theme.base0B} #${theme.base0B} #${theme.base00}
            active_workspace #${theme.base03} #${theme.base01} #${theme.base05}
            inactive_workspace #${theme.base00} #${theme.base00} #${theme.base03}
            urgent_workspace #${theme.base08} #${theme.base08} #${theme.base00}
          }
        }
      '';
    };
  };
}
