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
        (mkTuple [ "xkb" "us" ])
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
