{
  config,
  lib,
  pkgs,
  ...
}: let
  cfg = config.hydenix.hm.hyde;
  hydeFiles = import ./utils/hydeFiles.nix {inherit lib pkgs;};
in {
  options.hydenix.hm.hyde = {
    enable = lib.mkOption {
      type = lib.types.bool;
      default = config.hydenix.hm.enable;
      description = "Enable hyde module";
    };
  };

  # TODO: review stateful files in hyde module
  config = lib.mkIf cfg.enable {
    home.packages = with pkgs; [
      hyde
      Bibata-Modern-Ice
      Tela-circle-dracula
      kdePackages.kconfig # kwriteconfig6; without it, HyDE's theme switch loses most of the text colors it sets in kdeglobals
      wf-recorder # screen recorder for wlroots-based compositors such as sway
      pyamdgpuinfo
      hyprquery
      hydectl
      hyde-config

      # fonts
      maple-mono.truetype
      nerd-fonts.caskaydia-cove
      nerd-fonts.jetbrains-mono
      nerd-fonts.mononoki
      noto-fonts-cjk-sans
    ];

    # theme.switch.sh applies a theme to Hyprland only when this file is readable; HyDE's uwsm env sets the same path
    home.sessionVariables = {
      HYPRLAND_CONFIG = "${config.xdg.dataHome}/hypr/hyde.lua";
    };
    # Add ~/.local/bin to PATH so that HyDE's startup, keybinds, waybar and hypridle can call hyde-shell
    home.sessionPath = ["$HOME/.local/bin"];

    # hyde-shell needs a writable XDG_RUNTIME_DIR, which is missing when activation runs at boot
    home.activation.hydeRuntimeDir = lib.hm.dag.entryBetween ["setAnimationPreset" "setShader" "setTheme" "setWorkflow"] ["mutableFileGeneration"] ''
      [ -w "''${XDG_RUNTIME_DIR:-/run/user/$UID}" ] || export XDG_RUNTIME_DIR="$(mktemp -d)"
    '';

    fonts.fontconfig.enable = true;

    # fixes cava from not initializing on boot
    home.activation.createCavaConfig = lib.hm.dag.entryAfter ["mutableFileGeneration"] ''
      run mkdir -p "$HOME/.config/cava"
      run touch "$HOME/.config/cava/config"
      run chmod 644 "$HOME/.config/cava/config"
    '';

    home.file =
      hydeFiles {} [
        ".config/MangoHud/MangoHud.conf"
        ".config/electron-flags.conf"
        ".local/share/kio/servicemenus/hydewallpaper.desktop"
        ".local/share/kxmlgui5/dolphin/dolphinui.rc"
      ]
      // hydeFiles {executable = true;} [".local/bin/hyde-shell"]
      // hydeFiles {
        recursive = true;
        executable = true;
      } [".local/lib/hyde"]
      // hydeFiles {recursive = true;} [
        ".local/share/fastfetch/presets/hyde"
        ".local/share/waybar/includes"
        ".local/share/waybar/layouts"
        ".local/share/waybar/menus"
        ".local/share/waybar/modules"
      ]
      // hydeFiles {
        recursive = true;
        mutable = true;
      } [
        ".config/hyde/wallbash"
        ".local/share/hyde"
        ".local/share/wallbash/"
        ".local/share/waybar/styles"
      ]
      # stateful files
      // hydeFiles {mutable = true;} [
        ".config/hyde/config.toml"
        ".local/share/dolphin/view_properties/global/.directory"
        ".local/share/icons/default/index.theme"
      ]
      // {
        ".local/lib/hyde/resetxdgportal.sh" = {
          text = ''
            #!/usr/bin/env bash

          '';
          executable = true;
          mutable = true;
          force = true;
        };
        ".local/share/icons/Wallbash-Icon" = {
          source = "${pkgs.hyde}/share/icons/Wallbash-Icon";
          force = true;
          recursive = true;
          mutable = true;
        };
        ".local/share/themes/Wallbash-Gtk" = {
          source = "${pkgs.hyde}/share/themes/Wallbash-Gtk";
          recursive = true;
          force = true;
          mutable = true;
        };
      };
  };
}
