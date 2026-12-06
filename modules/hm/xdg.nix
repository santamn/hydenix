{
  config,
  lib,
  pkgs,
  ...
}: let
  cfg = config.hydenix.hm.xdg;
  portals = with pkgs; [
    xdg-desktop-portal-hyprland
    xdg-desktop-portal-gtk
    xdg-desktop-portal
  ];
in {
  options.hydenix.hm.xdg = {
    enable = lib.mkOption {
      type = lib.types.bool;
      default = config.hydenix.hm.enable;
      description = "Enable XDG base directory specification";
    };
  };

  config = lib.mkIf cfg.enable {
    xdg = {
      enable = true;

      portal = {
        enable = true;
        extraPortals = portals;
        xdgOpenUsePortal = true;
        configPackages = portals;
      };

      mimeApps = {
        enable = true;
      };

      userDirs = {
        enable = true;
        createDirectories = true;
        # apps read the dirs from user-dirs.dirs; the default is still true, with a warning, while home.stateVersion < 26.05
        setSessionVariables = false;
      };
    };

    home.sessionVariables = {
      XDG_RUNTIME_DIR = "/run/user/$(id -u)";

      # Additional XDG-related variables
      LESSHISTFILE = "/tmp/less-hist";
      PARALLEL_HOME = "${config.xdg.configHome}/parallel";
      SCREENRC = "${config.xdg.configHome}/screen/screenrc";
    };
  };
}
