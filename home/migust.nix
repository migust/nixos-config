{ config, lib, pkgs, username, homeDirectory ? "/home/${username}", ... }:

let
  inherit (lib.hm.gvariant) mkTuple;
  homeDir = config.home.homeDirectory;
in
{
  home.username = username;
  home.homeDirectory = homeDirectory;
  home.stateVersion = "25.11";

  programs.home-manager.enable = true;

  xdg.enable = true;
  xdg.desktopEntries.nvim-ghostty = {
    name = "Neovim in Ghostty";
    genericName = "Text Editor";
    exec = "${homeDir}/.local/bin/nvim-ghostty-open %F";
    terminal = false;
    noDisplay = true;
    mimeType = [ "text/plain" ];
    categories = [ "Utility" "TextEditor" ];
  };
  xdg.mimeApps = {
    enable = true;
    defaultApplications = {
      "text/plain" = [ "nvim-ghostty.desktop" ];
    };
  };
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
    ${pkgs.xorg.setxkbmap}/bin/setxkbmap -layout us,us -variant altgr-intl,intl -option grp:alt_space_toggle
    slstatus &
    picom --config /etc/picom.conf &
    feh --randomize --bg-fill ${homeDir}/Pictures/Wallpapers/* &
  '';
  home.file.".local/bin/tmux-main-client" = {
    source = ./tmux-main-client.sh;
    executable = true;
  };
  home.file.".local/bin/nvim-ghostty-open" = {
    executable = true;
    text = ''
      #!/usr/bin/env bash
      exec ${pkgs.devour}/bin/devour ${pkgs.ghostty}/bin/ghostty -e ${pkgs.neovim}/bin/nvim "$@"
    '';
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
        (mkTuple [ "xkb" "us+altgr-intl" ])
        (mkTuple [ "xkb" "us+intl" ])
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
