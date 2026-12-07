{
  config,
  lib,
  pkgs,
  ...
}: let
  cfg = config.hydenix.hm.uwsm;
  hydeFiles = import ./utils/hydeFiles.nix {inherit lib pkgs;};
in {
  options.hydenix.hm.uwsm = {
    enable = lib.mkOption {
      type = lib.types.bool;
      default = config.hydenix.hm.enable;
      description = "Enable uwsm module";
    };
  };

  config = lib.mkIf cfg.enable {
    home.file = hydeFiles {} [
      ".config/uwsm/env"
      ".config/uwsm/env.d/00-hyde.sh"
      ".config/uwsm/env.d/01-gpu.sh"
      ".config/uwsm/env-hyprland"
      ".config/uwsm/env-hyprland.d/00-hyde.sh"
    ];
  };
}
