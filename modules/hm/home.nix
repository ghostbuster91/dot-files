{ pkgs, lib, username, pkgs-stable, pkgs-unstable, ... }: {

  home = {
    inherit username;
    homeDirectory = "/home/${username}";
    stateVersion = "22.05";
  };
  fonts.fontconfig.enable = true;
  # Home Manager needs a bit of information about you and the
  # paths it should manage.
  # home.username = "kghost";
  # home.homeDirectory = "/home/kghost";

  # This value determines the Home Manager release that your
  # configuration is compatible with. This helps avoid breakage
  # when a new Home Manager release introduces backwards
  # incompatible changes.
  #
  # You can update Home Manager without changing this value. See
  # the Home Manager release notes for a list of state version
  # changes in each release.
  # home.stateVersion = "22.05";

  # Let Home Manager install and manage itself.
  programs.home-manager.enable = true;

  # home.file.".config/nix/registry.json".text = builtins.toJSON {
  #   flakes =
  #     lib.mapAttrsToList
  #       (n: v: {
  #         exact = true;
  #         from = {
  #           id = n;
  #           type = "indirect";
  #         };
  #         to = {
  #           path = v.outPath;
  #           type = "path";
  #         };
  #       })
  #       inputs;
  #   version = 2;
  # };

  # nix.package = inputs.nix.packages.${pkgs.system}.nix;
  # nix.settings.nix-path = [
  #   "nixpkgs=${inputs.nixpkgs}"
  #   "home-manager=${inputs.home-manager}"
  # ];

  home.sessionVariables = {
    # DOCKER_HOST = "unix://$XDG_RUNTIME_DIR/docker.sock";
  };

  home.packages = [ pkgs-stable.slack ] ++ (with pkgs; [
    bat # better cat
    tokei # better cloc
    fd # faster find
    ripgrep # better grep
    procs # better ps
    pstree # tree like ps
    exiftool # extract metadata info

    dnsutils # dig etc
    traceroute
    nload
    speedtest-cli

    tree # display tree structure of directory
    jq # pretty-print json
    hexyl # pretty-print hex

    # Files
    dua # disk usage analyzer
    duf #FIXME currently it is hidden by some alias 
    nsxiv # image viewer

    # nix stuff
    nix-du
    nix-tree
    nixfmt
    nix-prefetch
    nurl # better prefetch
    nvd # compare nix derivations
    statix # nix linter
    nix-output-monitor

    # Overview
    htop
    fastfetch

    # xsel # for tmux-yank
    wl-clipboard
    unzip # also for vim

    sublime
    gh
    tig

    gnomeExtensions.tray-icons-reloaded
    # gnomeExtensions.appindicator # TODO test if both are needed
    gnome-tweaks
    jetbrains.idea-oss
    pkgs.kooha # screen recorder
    clapper # video player
    asciinema # terminal recorder
    powertop
    pkgs.signal-desktop
    vscode-fhs
    obsidian

    mattermost-desktop
    pkgs-unstable.opencode
    # claude-code is installed (wrapped) via programs.claude-code below.
  ]);

  programs = {
    # Declarative Claude Code. The module wraps the `claude` binary with a
    # home-manager-managed plugin dir holding a generated .mcp.json, so MCP
    # servers are registered without touching the CLI-owned (mutable)
    # ~/.claude.json. Registers the nvim-mcp server for every project.
    claude-code = {
      enable = true;
      package = pkgs-unstable.claude-code;
      mcpServers.nvim = {
        type = "stdio";
        # Absolute store path — no reliance on the binary being on PATH.
        command = lib.getExe pkgs-stable.nvim-mcp;
        # --connect auto pre-connects to any nvim socket already open in the
        # git root at server startup; get_targets/connect handle the rest
        # on demand. The p_nvim-mcp plugin opens that socket via serverstart().
        args = [ "--connect" "auto" ];
      };
    };
    eza = {
      enable = true;
    };
    fzf = {
      enable = true;
      enableZshIntegration = true;
    };
    direnv = {
      enable = true;
      nix-direnv.enable = true;
      stdlib = ''
        unset LD_LIBRARY_PATH
      '';
    };
    nix-index = {
      enable = true;
      enableZshIntegration = true;
    };
  };
  xdg.configFile."mimeapps.list".force = true;
  xdg.mimeApps = {
    enable = true;
    associations.added = {
      "text/plain" = [ "sublime2.desktop" ];
    };
    defaultApplications = {
      "text/plain" = [ "sublime2.desktop" ];
    };
  };

  dconf = {
    enable = true;
    settings = {
      "org/gnome/shell" = {
        disable-user-extensions = false;

        # `gnome-extensions list` for a list
        enabled-extensions = [
          "trayIconsReloaded@selfmade.pl"
        ];
      };
      "org.gnome.desktop.input-sources" = {
        show-all-sources = "false";
        xkb-options = "['numpad:shift3', 'numpad:microsoft']";
        per-window = "false";
        current = "uint32 0";
        mru-sources = "@a(ss) []";
        sources = "[('xkb', 'pl')]";
      };
      # Suspend when idle on battery and blank the screen; otherwise an idle
      # laptop stays fully awake at 100% backlight (~20W) and drains the
      # battery in a few hours. On AC we only blank the screen, never suspend.
      "org/gnome/settings-daemon/plugins/power" = {
        sleep-inactive-battery-type = "suspend";
        sleep-inactive-battery-timeout = lib.hm.gvariant.mkInt32 3600; # 60 min
        sleep-inactive-ac-type = "nothing";
        idle-dim = true;
      };
      "org/gnome/desktop/session" = {
        idle-delay = lib.hm.gvariant.mkUint32 300; # blank screen after 5 min
      };
      "org/gnome/settings-daemon/plugins/media-keys" = {
        custom-keybindings = [
          "/org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/custom0/"
        ];
      };
      "org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/custom0" =
        {
          binding = "<Primary><Alt>f";
          command = "alacritty";
          name = "open-terminal";
        };
    };
  };
}


