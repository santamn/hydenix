{
  config,
  lib,
  pkgs,
  ...
}: let
  cfg = config.hydenix.boot;
in {
  options.hydenix.boot = {
    enable = lib.mkOption {
      type = lib.types.bool;
      default = config.hydenix.enable;
      description = "Enable boot module";
    };

    useSystemdBoot = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Whether to use systemd-boot (true) or GRUB (false)";
    };

    grubTheme = lib.mkOption {
      type = lib.types.enum [
        "Retroboot"
        "Pochita"
      ];
      default = "Retroboot";
      description = "GRUB theme to use, use either `Retroboot` or `Pochita`";
    };

    grubExtraConfig = lib.mkOption {
      type = lib.types.lines;
      default = "";
      description = "Additional configuration for GRUB";
    };

    kernelPackages = lib.mkOption {
      type = lib.types.attrs;
      default = pkgs.linuxPackages_zen;
      description = "Kernel packages to use";
    };
  };

  config = lib.mkIf cfg.enable {
    boot = {
      inherit (cfg) kernelPackages;
      loader = {
        efi.canTouchEfiVariables = true;
        systemd-boot = lib.mkIf cfg.useSystemdBoot {
          enable = true;
          consoleMode = "auto";
          editor = false; # Disable the GRUB editor for security
        };
        grub = lib.mkIf (!cfg.useSystemdBoot) {
          enable = true;
          efiSupport = true;
          device = "nodev";
          useOSProber = true;
          theme = "${pkgs.hyde}/share/grub/themes/${cfg.grubTheme}";
          extraConfig = cfg.grubExtraConfig;
        };
      };
    };
  };
}
