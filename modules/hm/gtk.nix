{
  config,
  lib,
  pkgs,
  ...
}: let
  cfg = config.hydenix.hm.gtk;
  hydeFiles = import ./utils/hydeFiles.nix {inherit lib pkgs;};
in {
  options.hydenix.hm.gtk = {
    enable = lib.mkOption {
      type = lib.types.bool;
      default = config.hydenix.hm.enable;
      description = "Enable gtk module";
    };
  };

  config = lib.mkIf cfg.enable {
    home.packages = with pkgs; [
      gtk3
      gtk4
      glib
      gsettings-desktop-schemas
      gnome-settings-daemon
      gnome-tweaks
      nwg-look
      adwaita-icon-theme
      emote
    ];
    home.file =
      hydeFiles {} [".config/nwg-look/config"]
      # stateful files
      # TODO: might flash on initial theme change, unnecessary?
      // hydeFiles {mutable = true;} [
        ".config/gtk-3.0/settings.ini"
        ".gtkrc-2.0"
        ".config/xsettingsd/xsettingsd.conf"
      ];
  };
}
