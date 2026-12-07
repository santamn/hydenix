{
  config,
  lib,
  pkgs,
  ...
}: let
  cfg = config.hydenix.hm.dolphin;
  hydeFiles = import ./utils/hydeFiles.nix {inherit lib pkgs;};
in {
  options.hydenix.hm.dolphin = {
    enable = lib.mkOption {
      type = lib.types.bool;
      default = config.hydenix.hm.enable;
      description = "Enable dolphin module";
    };
  };

  config = lib.mkIf cfg.enable {
    home.packages = with pkgs.kdePackages; [
      dolphin # KDE file manager
      qtimageformats # Image format support for Qt5
      ffmpegthumbs # Video thumbnail support
      kde-cli-tools # KDE command line utilities
      kdegraphics-thumbnailers # KDE graphics thumbnails
      kimageformats # Additional image format support for KDE
      qtsvg # SVG support
      kio # KDE I/O framework
      kio-extras # Additional KDE I/O protocols
      kwayland # KDE Wayland integration
    ];

    xdg.mimeApps = {
      defaultApplications = {
        "inode/directory" = ["org.kde.dolphin.desktop"];
        "x-scheme-handler/file" = ["org.kde.dolphin.desktop"];
        "x-scheme-handler/about" = ["org.kde.dolphin.desktop"];
      };
    };

    home.file =
      hydeFiles {} [
        ".config/dolphinrc"
        ".config/baloofilerc"
        ".config/menus/applications.menu"
      ]
      # stateful file for themes
      // hydeFiles {mutable = true;} [".config/kdeglobals"];
  };
}
