{ config, lib, pkgs, username, homeDirectory ? "/home/${username}", ... }:

let
  inherit (lib.hm.gvariant) mkTuple;
  homeDir = config.home.homeDirectory;
  swayScreenshot = pkgs.writeShellScriptBin "sway-screenshot" ''
    set -eu

    tmpfile="$(mktemp --suffix=.png)"
    region="$(${pkgs.slurp}/bin/slurp)"

    [ -n "$region" ] || exit 0

    ${pkgs.grim}/bin/grim -g "$region" "$tmpfile"
    ${pkgs.satty}/bin/satty --filename "$tmpfile" --output-filename "$tmpfile"
  '';
in
{
  home.username = username;
  home.homeDirectory = homeDirectory;
  home.stateVersion = "25.11";

  programs.home-manager.enable = true;

  systemd.user.services.fcitx5 = {
    Unit = {
      Description = "Fcitx5 Input Method";
      PartOf = [ "sway-session.target" ];
      After = [ "sway-session.target" ];
    };
    Service = {
      Type = "dbus";
      BusName = "org.fcitx.Fcitx5";
      ExecStart = "${pkgs.fcitx5}/bin/fcitx5";
      Restart = "on-failure";
      RestartSec = 1;
    };
    Install = {
      WantedBy = [ "sway-session.target" ];
    };
  };

  xdg.enable = true;
  xdg.configFile."nvim" = {
    source = ./nvim;
    recursive = true;
  };
  xdg.configFile."alacritty/alacritty.toml".source = ./alacritty/alacritty.toml;
  xdg.configFile."autostart/picom.desktop".text = ''
    [Desktop Entry]
    Type=Application
    Name=picom
    Hidden=true
  '';
  xdg.configFile."kanata/kanata.kbd".source = ./kanata/kanata.kbd;
  xdg.configFile."ghostty/config.ghostty".source = ./ghostty/config.ghostty;
  xdg.configFile."rofi/config.rasi".text = ''
    configuration {
      modi: "drun,run,window";
      show-icons: true;
      drun-display-format: "{name}";
      disable-history: false;
      hover-select: true;
      me-select-entry: "";
      me-accept-entry: "MousePrimary";
      font: "JetBrainsMono Nerd Font 12";
    }

    * {
      bg: #0b0f14ee;
      bg-alt: #121820ee;
      fg: #e5e7ebff;
      fg-muted: #9ca3afff;
      accent: #9ca3afff;
      accent-2: #9ca3afff;
      urgent: #9ca3afff;
      border: #252b36ff;
      selected: #1a212cff;
      active: #1a212cff;
      urgent-bg: #1a212cff;
      background-color: transparent;
      text-color: @fg;
    }

    window {
      width: 38%;
      location: north;
      y-offset: 40px;
      anchor: north;
      transparency: "real";
      border: 1px;
      border-color: @border;
      border-radius: 18px;
      background-color: @bg;
      padding: 18px;
    }

    mainbox {
      spacing: 14px;
      children: [ inputbar, message, listview ];
    }

    inputbar {
      background-color: @bg-alt;
      border-radius: 14px;
      padding: 12px 14px;
      spacing: 10px;
      children: [ prompt, entry ];
    }

    prompt {
      text-color: @fg-muted;
      enabled: true;
      background-color: transparent;
    }

    entry {
      placeholder: "Buscar app o comando";
      placeholder-color: @fg-muted;
      text-color: @fg;
      background-color: transparent;
    }

    message {
      background-color: transparent;
    }

    listview {
      lines: 10;
      columns: 1;
      fixed-height: false;
      dynamic: true;
      scrollbar: false;
      background-color: transparent;
      spacing: 8px;
    }

    element {
      background-color: transparent;
      text-color: @fg;
      border-radius: 12px;
      padding: 10px 12px;
    }

    element normal.normal {
      background-color: transparent;
      text-color: @fg;
    }

    element normal.active {
      background-color: transparent;
      text-color: @fg;
    }

    element normal.urgent {
      background-color: transparent;
      text-color: @fg;
    }

    element alternate.normal {
      background-color: transparent;
      text-color: @fg;
    }

    element alternate.active {
      background-color: transparent;
      text-color: @fg;
    }

    element alternate.urgent {
      background-color: transparent;
      text-color: @fg;
    }

    element selected.normal {
      background-color: @selected;
      text-color: @fg;
      border: 1px;
      border-color: @border;
    }

    element selected.active {
      background-color: @active;
      text-color: @fg;
      border: 1px;
      border-color: @border;
    }

    element selected.urgent {
      background-color: @urgent-bg;
      text-color: @fg;
      border: 1px;
      border-color: @border;
    }

    element-text {
      background-color: transparent;
      text-color: inherit;
      vertical-align: 0.5;
    }

    element-icon {
      size: 1.1em;
      background-color: transparent;
    }
  '';
  programs.waybar = {
    enable = true;
    systemd = {
      enable = true;
      target = "sway-session.target";
    };
    settings = {
      mainBar = {
        layer = "top";
        position = "top";
        height = 30;
        margin-top = 8;
        margin-left = 10;
        margin-right = 10;
        spacing = 8;
        modules-left = [ "sway/workspaces" "sway/window" ];
        modules-right = [ "cpu" "memory" "network" "pulseaudio" "battery" "clock" ];

        "sway/workspaces" = {
          disable-scroll = true;
          all-outputs = true;
          format = "{name}";
        };

        "sway/window" = {
          max-length = 70;
          separate-outputs = true;
        };

        cpu = {
          format = "cpu {usage}%";
          interval = 2;
          states = {
            warning = 70;
            critical = 90;
          };
        };

        memory = {
          format = "ram {percentage}%";
          interval = 4;
          states = {
            warning = 75;
            critical = 90;
          };
        };

        network = {
          format-wifi = "wifi {essid}";
          format-ethernet = "eth";
          format-disconnected = "offline";
          tooltip-format = "{ifname} via {gwaddr}";
        };

        pulseaudio = {
          format = "vol {volume}%";
          format-muted = "mute";
        };

        battery = {
          format = "bat {capacity}%";
          format-charging = "bat {capacity}%+";
          format-plugged = "bat {capacity}%";
        };

        clock = {
          format = "{:%a %d %b  %H:%M}";
        };
      };
    };
    style = ''
    * {
      border: none;
      border-radius: 0;
      font-family: "JetBrainsMono Nerd Font";
      font-size: 12px;
    }

    window#waybar {
      background: transparent;
      color: #e5e7eb;
    }

    .modules-left,
    .modules-right {
      margin: 0;
    }

    #workspaces,
    #window,
    #cpu,
    #memory,
    #network,
    #pulseaudio,
    #battery,
    #clock {
      background: rgba(15, 23, 42, 0.78);
      color: #dbe4ee;
      border: 1px solid rgba(51, 65, 85, 0.75);
      border-radius: 12px;
      padding: 2px 10px;
      margin: 0 2px;
    }

    #workspaces {
      padding: 0 6px;
    }

    #workspaces button {
      padding: 2px 9px;
      margin: 1px 3px;
      border-radius: 8px;
      color: #cbd5e1;
      background: transparent;
    }

    #workspaces button:hover {
      background: rgba(30, 41, 59, 0.9);
      box-shadow: none;
      color: #f8fafc;
    }

    #workspaces button.focused {
      background: rgba(226, 232, 240, 0.18);
      color: #f8fafc;
    }

    #workspaces button.urgent {
      background: #7f1d1d;
      color: #fef2f2;
    }

    #window {
      min-width: 240px;
      color: #f8fafc;
    }

    #clock {
      color: #f8fafc;
      font-weight: 700;
    }

    #cpu.warning,
    #cpu.critical,
    #memory.warning,
    #memory.critical,
    #battery.warning,
    #battery.critical {
      color: #f87171;
    }
  '';
  };
  xdg.configFile."sway/config".text = ''
    set $mod Mod4
    set $left h
    set $down j
    set $up k
    set $right l
    font pango:JetBrainsMono Nerd Font 11
    floating_modifier $mod normal
    default_border pixel 2
    default_floating_border pixel 2
    focus_follows_mouse yes

    input type:keyboard {
        xkb_layout us,us
        xkb_variant intl,altgr-intl
        xkb_options grp:alt_space_toggle
    }

    output * bg #0f172a solid_color

    exec_always --no-startup-id sh -c 'dbus-update-activation-environment --systemd DISPLAY WAYLAND_DISPLAY SWAYSOCK XDG_CURRENT_DESKTOP=sway XDG_SESSION_TYPE=wayland GTK_IM_MODULE QT_IM_MODULE XMODIFIERS && systemctl --user import-environment DISPLAY WAYLAND_DISPLAY SWAYSOCK XDG_CURRENT_DESKTOP XDG_SESSION_TYPE DBUS_SESSION_BUS_ADDRESS GTK_IM_MODULE QT_IM_MODULE XMODIFIERS && systemctl --user start sway-session.target'
    exec_always --no-startup-id sh -c 'wallpaper="$(find "$HOME/Pictures/Wallpapers" -maxdepth 2 -type f \( -iname "*.jpg" -o -iname "*.jpeg" -o -iname "*.png" -o -iname "*.webp" -o -iname "*.jxl" \) | shuf -n 1)"; if [ -n "$wallpaper" ]; then exec swaybg -i "$wallpaper" -m fill; else exec swaybg -c "#0f172a"; fi'
    exec_always --no-startup-id mako

    bindsym $mod+Return exec sh -c 'systemctl --user start fcitx5.service && env -u DISPLAY GDK_BACKEND=wayland GTK_USE_PORTAL=0 ${pkgs.ghostty}/bin/ghostty'
    bindsym $mod+d exec ${pkgs.rofi}/bin/rofi -show drun
    bindsym XF86MonBrightnessUp exec ${pkgs.brightnessctl}/bin/brightnessctl set +5%
    bindsym XF86MonBrightnessDown exec ${pkgs.brightnessctl}/bin/brightnessctl set 5%-
    bindsym XF86AudioRaiseVolume exec ${pkgs.pamixer}/bin/pamixer -i 5
    bindsym XF86AudioLowerVolume exec ${pkgs.pamixer}/bin/pamixer -d 5
    bindsym XF86AudioMute exec ${pkgs.pamixer}/bin/pamixer -t
    bindsym $mod+Shift+s exec ${swayScreenshot}/bin/sway-screenshot
    bindsym Shift+Print exec ${pkgs.grim}/bin/grim - | ${pkgs.wl-clipboard}/bin/wl-copy

    bindsym $mod+Shift+q kill
    bindsym $mod+Shift+e exec swaynag -t warning -m 'Salir de Sway?' -B 'Sí' 'swaymsg exit'
    bindsym $mod+Shift+r reload
    bindsym $mod+Shift+c reload

    bindsym $mod+$left focus left
    bindsym $mod+$down focus down
    bindsym $mod+$up focus up
    bindsym $mod+$right focus right

    bindsym $mod+Shift+$left move left
    bindsym $mod+Shift+$down move down
    bindsym $mod+Shift+$up move up
    bindsym $mod+Shift+$right move right

    bindsym $mod+1 workspace number 1
    bindsym $mod+2 workspace number 2
    bindsym $mod+3 workspace number 3
    bindsym $mod+4 workspace number 4
    bindsym $mod+5 workspace number 5
    bindsym $mod+6 workspace number 6
    bindsym $mod+7 workspace number 7
    bindsym $mod+8 workspace number 8
    bindsym $mod+9 workspace number 9

    bindsym $mod+Shift+1 move container to workspace number 1
    bindsym $mod+Shift+2 move container to workspace number 2
    bindsym $mod+Shift+3 move container to workspace number 3
    bindsym $mod+Shift+4 move container to workspace number 4
    bindsym $mod+Shift+5 move container to workspace number 5
    bindsym $mod+Shift+6 move container to workspace number 6
    bindsym $mod+Shift+7 move container to workspace number 7
    bindsym $mod+Shift+8 move container to workspace number 8
    bindsym $mod+Shift+9 move container to workspace number 9

    bindsym $mod+b splith
    bindsym $mod+v splitv
    bindsym $mod+f fullscreen toggle
    bindsym $mod+space floating toggle
    bindsym $mod+s layout stacking
    bindsym $mod+w layout tabbed
    bindsym $mod+e layout toggle split

    bindsym $mod+r mode resize
    mode resize {
      bindsym $left resize shrink width 10px
      bindsym $down resize grow height 10px
      bindsym $up resize shrink height 10px
      bindsym $right resize grow width 10px
      bindsym Return mode default
      bindsym Escape mode default
    }
  '';
  xdg.configFile."gtk-3.0/bookmarks".text = ''
    file://${homeDir}/Documents
    file://${homeDir}/Music
    file://${homeDir}/Pictures
    file://${homeDir}/Videos
    file://${homeDir}/Downloads
  '';
  xdg.configFile."zen/profiles.ini".source = ./zen/profiles.ini;
  xdg.configFile."zen/portable-default/user.js".source = ./zen/portable-default/user.js;
  xdg.configFile."zen/portable-default/zen-keyboard-shortcuts.json".source =
    ./zen/portable-default/zen-keyboard-shortcuts.json;
  xdg.configFile."zen/portable-default/zen-themes.json".source =
    ./zen/portable-default/zen-themes.json;

  home.file.".xprofile".text = ''
    slstatus &
    picom --config /etc/picom.conf &
    feh --randomize --bg-fill ${homeDir}/Pictures/Wallpapers/* &
  '';
  home.file.".local/bin/tmux-main-client" = {
    source = ./tmux-main-client.sh;
    executable = true;
  };
  home.file.".npmrc".source = ./npmrc;
  home.file.".tmux.conf".source = ./tmux.conf;

  home.packages = [
    pkgs.antigravity
  ];

  dconf.settings = {
    "org/gnome/desktop/background" = {
      color-shading-type = "solid";
      picture-options = "zoom";
      picture-uri = "file:///run/current-system/sw/share/backgrounds/gnome/tarkov-pills-l.jxl";
      picture-uri-dark = "file:///run/current-system/sw/share/backgrounds/gnome/tarkov-pills-d.jxl";
      primary-color = "#77767B";
      secondary-color = "#000000";
    };

    "org/gnome/desktop/screensaver" = {
      color-shading-type = "solid";
      picture-options = "zoom";
      picture-uri = "file:///run/current-system/sw/share/backgrounds/gnome/tarkov-pills-l.jxl";
      primary-color = "#77767B";
      secondary-color = "#000000";
    };

    "org/gnome/desktop/input-sources" = {
      sources = [
        (mkTuple [ "xkb" "us+intl" ])
        (mkTuple [ "xkb" "us+altgr-intl" ])
      ];
      xkb-options = [ "grp:alt_space_toggle" ];
    };

    "org/gnome/desktop/interface" = {
      accent-color = "teal";
      color-scheme = "prefer-dark";
    };

    "org/gnome/nautilus/icon-view" = {
      default-zoom-level = "small-plus";
    };

    "org/gnome/nautilus/preferences" = {
      default-folder-viewer = "icon-view";
      migrated-gtk-settings = true;
    };

    "org/gnome/shell" = {
      favorite-apps = [
        "org.gnome.Epiphany.desktop"
        "zen-beta.desktop"
        "org.gnome.Geary.desktop"
        "org.gnome.Calendar.desktop"
        "org.gnome.Music.desktop"
        "org.gnome.Nautilus.desktop"
      ];
      last-selected-power-profile = "power-saver";
      welcome-dialog-last-shown-version = "49.2";
    };

    "org/gtk/gtk4/settings/file-chooser" = {
      show-hidden = true;
    };
  };
}
