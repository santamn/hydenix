{
  config,
  lib,
  pkgs,
  ...
}: let
  cfg = config.hydenix.hm.wlogout;
  hydeFiles = import ./utils/hydeFiles.nix {inherit lib pkgs;};
in {
  options.hydenix.hm.wlogout = {
    enable = lib.mkOption {
      type = lib.types.bool;
      default = config.hydenix.hm.enable;
      description = "Enable logout module";
    };
  };

  config = lib.mkIf cfg.enable {
    home.packages = with pkgs; [
      wlogout # logout menu
    ];

    home.file =
      # icons
      hydeFiles {recursive = true;} [".config/wlogout/icons/"]
      # Stateful files with themes
      // hydeFiles {mutable = true;} [
        ".config/wlogout/layout_1"
        ".config/wlogout/style_1.css"
        ".config/wlogout/layout_2"
        ".config/wlogout/style_2.css"
      ];
  };
}
