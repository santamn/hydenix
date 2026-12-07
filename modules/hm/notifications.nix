{
  config,
  lib,
  pkgs,
  ...
}: let
  cfg = config.hydenix.hm.notifications;
  hydeFiles = import ./utils/hydeFiles.nix {inherit lib pkgs;};
in {
  options.hydenix.hm.notifications = {
    enable = lib.mkOption {
      type = lib.types.bool;
      default = config.hydenix.hm.enable;
      description = "Enable notifications module";
    };

    dunst = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = true;
        description = "Enable dunst notification daemon";
      };
    };

    swaync = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Enable SwayNC notification daemon";
      };
    };
  };

  config = lib.mkIf cfg.enable (lib.mkMerge [
    # Dunst (default)
    (lib.mkIf cfg.dunst.enable {
      home.packages = with pkgs; [
        dunst # notification daemon
      ];

      home.file = hydeFiles {mutable = true;} [
        ".config/dunst/dunstrc"
        ".config/dunst/dunst.conf"
      ];
    })

    # SwayNC (optional alternative)
    (lib.mkIf cfg.swaync.enable {
      home.packages = with pkgs; [
        swaynotificationcenter
      ];

      home.file = hydeFiles {mutable = true;} [
        ".config/swaync/config.json"
        ".config/swaync/style.css"
        ".config/swaync/user-style.css"
      ];
    })
  ]);
}
