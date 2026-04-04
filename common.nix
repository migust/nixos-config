{ hostName, username, config, pkgs, ... }:

let
  border0 = pkgs.callPackage ./pkgs/border0.nix { };
  mySlock = pkgs.slock.override {
    conf = builtins.readFile ./slock-config.h;
  };
  mySlstatus = pkgs.slstatus.override {
    conf = builtins.readFile ./slstatus-config.h;
  };
in
{
  nix.settings.experimental-features = [ "nix-command" "flakes" ];

  networking.hostName = hostName;
  networking.networkmanager.enable = true;
  services.tailscale.enable = true;

  time.timeZone = "America/La_Paz";

  i18n.defaultLocale = "en_US.UTF-8";
  i18n.inputMethod = {
    enable = true;
    type = "fcitx5";
    fcitx5.addons = with pkgs; [ fcitx5-gtk ];
  };
  i18n.extraLocaleSettings = {
    LC_ADDRESS = "es_BO.UTF-8";
    LC_IDENTIFICATION = "es_BO.UTF-8";
    LC_MEASUREMENT = "es_BO.UTF-8";
    LC_MONETARY = "es_BO.UTF-8";
    LC_NAME = "es_BO.UTF-8";
    LC_NUMERIC = "es_BO.UTF-8";
    LC_PAPER = "es_BO.UTF-8";
    LC_TELEPHONE = "es_BO.UTF-8";
    LC_TIME = "es_BO.UTF-8";
  };
  services.xserver.enable = true;
  services.displayManager.gdm.enable = true;
  services.desktopManager.gnome.enable = true;
  services.xserver.windowManager.dwm.enable = true;
  services.xserver.windowManager.dwm.package = pkgs.dwm.override {
    conf = ./dwm-config.h;
  };
  programs.sway = {
    enable = true;
    wrapperFeatures.gtk = true;
  };
  services.xserver.xkb = {
    layout = "us,us";
    variant = ",intl";
    options = "grp:alt_space_toggle";
  };

  xdg.portal = {
    enable = true;
    extraPortals = with pkgs; [
      xdg-desktop-portal-wlr
      xdg-desktop-portal-gtk
    ];
    config.sway = {
      default = [ "gtk" ];
      "org.freedesktop.impl.portal.ScreenCast" = [ "wlr" ];
      "org.freedesktop.impl.portal.Screenshot" = [ "wlr" ];
      "org.freedesktop.impl.portal.Secret" = [ "gnome-keyring" ];
    };
  };

  services.printing.enable = true;

  services.pulseaudio.enable = false;
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
  };

  users.users = {
    "${username}" = {
      isNormalUser = true;
      description = username;
      extraGroups = [ "networkmanager" "wheel" "video" "docker" ];
      packages = with pkgs; [ ];
    };
  };

  programs.firefox.enable = true;

  nixpkgs.config.allowUnfree = true;
  fonts.packages = [
    pkgs.nerd-fonts.jetbrains-mono
  ];

  environment.systemPackages = [
    mySlstatus
    pkgs.polkit_gnome
  ] ++ (with pkgs; [
    sway
    waybar
    foot
    rofi
    mako
    swaybg
    wl-clipboard
    cliphist
    grim
    slurp
    satty
    wlsunset
    playerctl
    pamixer
    pavucontrol
    neovim
    git
    curl
    wget
    unzip
    gcc
    nodejs
    python3
    ripgrep
    fd
    postgresql
    php
    phpPackages.composer
    phpactor
    phpstan
    phpPackages.php-cs-fixer
    lua-language-server
    typescript-language-server
    vscode-langservers-extracted
    stylua
    prettierd
    tree-sitter
    bubblewrap
    ghostty
    alacritty
    kanata
    tmux
    dmenu
    fzf
    blesh
    fastfetch
    wireshark
    lazygit
    insomnia
    dbeaver-bin
    libreoffice
    onlyoffice-desktopeditors
    masterpdfeditor
    zathura
    gimp3
    inkscape
    typst
    tinymist
    chromium
    border0
    flameshot
    xclip
    picom
    feh
    brightnessctl
    nautilus
    rustdesk
    anydesk
    opencode
    gnome-boxes
    kanata
  ]);

  virtualisation.docker.enable = true;

  services.kanata = {
    enable = true;
    keyboards.main = {
      configFile = ./home/kanata/kanata.kbd;
      devices = [ ];
    };
  };

  security.polkit.enable = true;

  systemd.user.services.polkit-gnome-authentication-agent-1 = {
    description = "polkit-gnome-authentication-agent-1";
    wantedBy = [ "graphical-session.target" "sway-session.target" ];
    wants = [ "graphical-session.target" "sway-session.target" ];
    after = [ "graphical-session.target" "sway-session.target" ];
    serviceConfig = {
      Type = "simple";
      ExecStart = "${pkgs.polkit_gnome}/libexec/polkit-gnome-authentication-agent-1";
      Restart = "on-failure";
      RestartSec = 1;
      TimeoutStopSec = 10;
    };
  };

  system.stateVersion = "25.11";

  programs.bash = {
    completion.enable = true;
    shellAliases = {
      ll = "ls -alF";
      la = "ls -A";
      l = "ls -CF";
      ".." = "cd ..";
      "..." = "cd ../..";
      "...." = "cd ../../..";
      mkdir = "mkdir -pv";
      cp = "cp -i";
      mv = "mv -i";
      rm = "rm -i";
      df = "df -h";
      du = "du -h";
      free = "free -h";
      ps = "ps auxf";
      psg = "ps aux | grep";
      h = "history";
      c = "clear";
      q = "exit";
      ls = "ls --color=auto";
      grep = "grep --color=auto";
      fgrep = "fgrep --color=auto";
      egrep = "egrep --color=auto";
    };

    interactiveShellInit = ''
      export HISTCONTROL=ignoreboth:erasedups
      export HISTIGNORE='ls:ll:la:l:pwd:clear:history:exit:bg:fg'
      export HISTSIZE=10000
      export HISTFILESIZE=20000
      export HISTTIMEFORMAT='%F %T '
      shopt -s histappend
      shopt -s cmdhist
      shopt -s lithist

      shopt -s autocd
      shopt -s cdspell
      shopt -s dirspell
      shopt -s checkwinsize
      shopt -s extglob
      shopt -s progcomp_alias

      shopt -s globstar
      shopt -s nullglob
      shopt -s dotglob

      export EDITOR="nvim"
      export PAGER="less"
      export LESS="-R"

      bind 'set completion-ignore-case on'
      bind 'set completion-map-case on'
      bind 'set show-all-if-ambiguous on'
      bind 'set menu-complete-display-prefix on'
      bind 'set colored-stats on'
      bind 'set colored-completion-prefix on'
      bind 'set visible-stats on'
      bind 'set mark-symlinked-directories on'
      bind 'set page-completions off'

      [[ -d "$HOME/.cargo/bin" ]] && export PATH="$HOME/.cargo/bin:$PATH"
      [[ -d "$HOME/.local/bin" ]] && export PATH="$HOME/.local/bin:$PATH"
      [[ -d "$HOME/bin" ]] && export PATH="$HOME/bin:$PATH"
      [[ -d "$HOME/.npm-global/bin" ]] && export PATH="$HOME/.npm-global/bin:$PATH"

      git_prompt="${pkgs.git}/share/git/contrib/completion/git-prompt.sh"
      if [ -f "$git_prompt" ]; then
        source "$git_prompt"
        export GIT_PS1_SHOWDIRTYSTATE=1
        export GIT_PS1_SHOWSTASHSTATE=1
        export GIT_PS1_SHOWUNTRACKEDFILES=1
        export GIT_PS1_SHOWUPSTREAM="auto"
        export GIT_PS1_SHOWCOLORHINTS=1
      fi

      if command -v fzf >/dev/null 2>&1; then
        export FZF_DEFAULT_COMMAND='fd --type f --hidden --follow --exclude .git'
        export FZF_COMPLETION_TRIGGER='**'
        export FZF_DEFAULT_OPTS='--height 40% --layout=reverse --border'
        export FZF_CTRL_T_OPTS='--preview="if [ -d {} ]; then ls -la {}; else head -100 {}; fi"'
        export FZF_ALT_C_OPTS='--preview="ls -la {}"'

        if command -v fd >/dev/null 2>&1; then
          export FZF_CTRL_T_COMMAND="$FZF_DEFAULT_COMMAND"

          _fzf_compgen_path() {
            fd --hidden --follow --exclude .git . "$1"
          }

          _fzf_compgen_dir() {
            fd --type d --hidden --follow --exclude .git . "$1"
          }
        fi
      fi

      mkcd() { mkdir -p "$1" && cd "$1"; }
      ff() { find . -iname "*$1*" 2>/dev/null; }
      hg() { history | grep "$1"; }

      extract() {
        if [ -f "$1" ]; then
          case $1 in
            *.tar.bz2) tar xjf "$1" ;;
            *.tar.gz) tar xzf "$1" ;;
            *.bz2) bunzip2 "$1" ;;
            *.rar) unrar x "$1" ;;
            *.gz) gunzip "$1" ;;
            *.tar) tar xf "$1" ;;
            *.tbz2) tar xjf "$1" ;;
            *.tgz) tar xzf "$1" ;;
            *.zip) unzip "$1" ;;
            *.Z) uncompress "$1" ;;
            *.7z) 7z x "$1" ;;
            *) echo "'$1' no se puede extraer con extract()" ;;
          esac
        else
          echo "'$1' no es un archivo valido"
        fi
      }

      sysinfo() {
        echo "Hostname: $(hostname)"
        echo "Kernel:   $(uname -r)"
        echo "Uptime:   $(uptime -p 2>/dev/null || uptime)"
        echo "Memory:   $(free -h | awk 'NR==2{printf "%.1f/%.1f GB (%.0f%%)", $3/1024/1024, $2/1024/1024, $3*100/$2}')"
        echo "Disk:     $(df -h / | awk 'NR==2{printf "%s/%s (%s)", $3, $2, $5}')"
      }

      set_prompt() {
        local exit_code=''${1:-$?}
        local reset color_dir color_git color_symbol symbol
        reset='\[\e[0m\]'
        color_dir='\[\e[1;34m\]'
        color_git='\[\e[1;33m\]'
        if [ $exit_code -eq 0 ]; then
          symbol="➜"; color_symbol='\[\e[1;32m\]'
        else
          symbol="➜"; color_symbol='\[\e[1;31m\]'
        fi
        PS1="''${color_symbol}''${symbol}''${reset} ''${color_dir}\w''${reset}"
        if type __git_ps1 &>/dev/null; then
          local git_info
          git_info=$(__git_ps1 " (%s)")
          [ -n "$git_info" ] && PS1+="''${color_git}''${git_info}''${reset}"
        fi
        PS1+=" "
      }

      __prompt_command() {
        local exit_code=$?
        history -a
        history -n
        set_prompt "$exit_code"
      }
      PROMPT_COMMAND=__prompt_command

      if [ -f ${pkgs.blesh}/share/blesh/ble.sh ]; then
        source ${pkgs.blesh}/share/blesh/ble.sh
        ble-import -d integration/fzf-completion
        ble-import -d integration/fzf-key-bindings
        ble-import -d integration/nix-completion
        bleopt complete_auto_complete=1
        bleopt complete_auto_delay=180
        bleopt complete_menu_style=desc
        ble-face -s auto_complete fg=245
      fi

      [ -f ~/.bashrc.local ] && source ~/.bashrc.local
    '';
  };

  programs.slock.enable = true;
  programs.slock.package = mySlock;
  programs.nix-ld.enable = true;
  programs.wireshark.enable = true;

  hardware.brillo.enable = true;

  services.kanata = {
    enable = true;
    keyboards.default.configFile = ./home/kanata/kanata.kbd;
  };

  environment.etc."picom.conf".source = ./picom.conf;
}
