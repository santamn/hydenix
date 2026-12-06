{
  config,
  lib,
  pkgs,
  ...
}: let
  cfg = config.hydenix.hm.qt;
  hydeFiles = import ./utils/hydeFiles.nix {inherit lib pkgs;};
in {
  options.hydenix.hm.qt = {
    enable = lib.mkOption {
      type = lib.types.bool;
      default = config.hydenix.hm.enable;
      description = "Enable qt module";
    };
  };

  config = lib.mkIf cfg.enable {
    home.packages = with pkgs; [
      kdePackages.qt6ct
      kdePackages.qtbase
      kdePackages.qtwayland
      kdePackages.qtstyleplugin-kvantum
      kdePackages.breeze-icons
      kdePackages.qtimageformats
      kdePackages.qtsvg
      kdePackages.qtwayland
    ];

    home.file =
      hydeFiles {} [
        ".config/qt5ct/qt5ct.conf"
        ".config/qt6ct/qt6ct.conf"
        ".config/menus/applications.menu"
      ]
      // hydeFiles {mutable = true;} [
        ".config/Kvantum/wallbash/wallbash.kvconfig"
        ".config/Kvantum/wallbash/wallbash.svg"
        ".config/Kvantum/kvantum.kvconfig"
        # stateful files
        ".config/kdeglobals"
        ".config/qt5ct/colors/wallbash.conf"
        ".config/qt6ct/colors/wallbash.conf"
      ];
  };
}
