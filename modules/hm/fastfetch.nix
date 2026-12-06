{
  config,
  lib,
  pkgs,
  ...
}: let
  cfg = config.hydenix.hm.fastfetch;
  hydeFiles = import ./utils/hydeFiles.nix {inherit lib pkgs;};
in {
  options.hydenix.hm.fastfetch = {
    enable = lib.mkOption {
      type = lib.types.bool;
      default = config.hydenix.hm.enable;
      description = "Enable fastfetch configuration";
    };
  };

  config = lib.mkIf cfg.enable {
    home.file =
      hydeFiles {} [".config/fastfetch/config.jsonc"]
      # TODO: add hydenix logo
      # TODO: custom logos and pick defaults
      // hydeFiles {recursive = true;} [".config/fastfetch/logo"];
  };
}
