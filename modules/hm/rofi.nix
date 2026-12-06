{
  config,
  lib,
  pkgs,
  ...
}: let
  cfg = config.hydenix.hm.rofi;
  hydeFiles = import ./utils/hydeFiles.nix {inherit lib pkgs;};
in {
  options.hydenix.hm.rofi = {
    enable = lib.mkOption {
      type = lib.types.bool;
      default = config.hydenix.hm.enable;
      description = "Enable rofi module";
    };
  };

  config = lib.mkIf cfg.enable {
    home.packages = with pkgs; [
      rofi # application launcher
    ];

    home.file =
      # stateful file, written by wallbash
      # .local/share/hyde/wallbash/theme/rofi.dcol
      hydeFiles {mutable = true;} [".config/rofi/theme.rasi"]
      // hydeFiles {
        recursive = true;
        mutable = true;
      } [
        ".local/share/hyde/rofi/assets/"
        ".local/share/hyde/rofi/themes/"
      ];

    home.activation.hydeRofiThemes = lib.hm.dag.entryAfter ["mutableFileGeneration"] ''
      run mkdir -p "$HOME/.local/share/rofi/themes"
      run find "$HOME/.local/share/hyde/rofi/themes" \( -type f -o -type l \) -exec ln -snf {} "$HOME/.local/share/rofi/themes/" \; 2>/dev/null || true
    '';
  };
}
