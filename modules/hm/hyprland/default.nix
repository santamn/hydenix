{
  config,
  lib,
  pkgs,
  ...
}: let
  cfg = config.hydenix.hm.hyprland;
  hydeFiles = import ../utils/hydeFiles.nix {inherit lib pkgs;};
  mkHyprConfig = import ./utils/mkHyprConfig.nix {inherit lib pkgs config;};
  mkPresetSelector = import ./utils/mkPresetSelector.nix {inherit lib pkgs config;};

  variables = builtins.concatStringsSep " " cfg.systemd.variables;
  extraCommands = builtins.concatStringsSep " " (map (f: "&& ${f}") cfg.systemd.extraCommands);
  # Runs once when Hyprland starts, like exec-once; a reload does not run it again
  systemdActivation = ''
    -- Hyprland 0.57 starts hyprland-session.target itself, before the handler below imports HYPRLAND_CONFIG.
    -- Leave the target to the handler, so setTheme.service and the other units it pulls in always see the variable.
    hl.env("HYPRLAND_NO_SD_TARGET", "1")
    hl.on("hyprland.start", function()
      hl.exec_cmd(${builtins.toJSON "${pkgs.dbus}/bin/dbus-update-activation-environment --systemd ${variables} ${extraCommands}"})
    end)
  '';

  # Writes hyprland.lua and fails the build on a Lua syntax error, which Hyprland would report only after login
  luaFile = text:
    pkgs.writeTextFile {
      name = "hyprland.lua";
      inherit text;
      checkPhase = ''
        ${pkgs.lua5_5}/bin/luac -p "$target" || {
          cat -n "$target" >&2
          echo "hydenix.hm.hyprland: hyprland.lua above is not valid Lua; since HyDE v26.08.21, extraConfig and overrideMain take Lua (see HyDE's MIGRATION-LUA.md)" >&2
          exit 1
        }
      '';
    };
in {
  imports = [
    ./options.nix
    ./shaders.nix
    (mkPresetSelector {
      name = "animations";
      dir = ".config/hypr/lua/animations";
      activation = "setAnimationPreset";
    })
    (mkPresetSelector {
      name = "workflows";
      dir = ".config/hypr/workflows";
      activation = "setWorkflow";
      extraNames = ["default"];
    })
    (mkHyprConfig {name = "hypridle";})
    (mkHyprConfig {name = "hyprlock";})
    (mkHyprConfig {name = "hyprsunset";})
  ];

  config = lib.mkIf cfg.enable {
    warnings = lib.optional (cfg.overrideMain != null && !cfg.suppressWarnings) "hydenix.hm.hyprland.overrideMain is overriding hydenix's hyprland.lua. Note this may break hydenix, hope you know what you're doing! (set hydenix.hm.hyprland.suppressWarnings = true to hide this warning)";

    # Always include packages and base setup
    home.packages = [
      pkgs.hyprutils
      pkgs.hyprpicker
      pkgs.hyprcursor
      pkgs.pyprland # HyDE's SUPER+ALT+T dropdown terminal
      (lib.mkIf cfg.hyprlock.enable pkgs.hyprlock)
      (lib.mkIf cfg.hyprsunset.enable pkgs.hyprsunset)
    ];

    # hyprlock sources the colors wallbash writes here
    home.activation.createHyprConfigs = lib.hm.dag.entryAfter ["mutableFileGeneration"] ''
      run mkdir -p "$HOME/.config/hypr/themes"
      run touch "$HOME/.config/hypr/themes/colors.conf"
      run chmod 644 "$HOME/.config/hypr/themes/colors.conf"
    '';

    home.file = lib.mkMerge [
      (hydeFiles {recursive = true;} [".local/share/hypr/"])
      (hydeFiles {} [".config/pypr/config.toml"])
      (lib.mkIf cfg.hyprlock.enable (hydeFiles {
        recursive = true;
        mutable = true;
      } [".config/hypr/hyprlock"]))
      {
        # The user layer that hyde.lua, HyDE's entry point, loads after its own config
        ".config/hypr/hyprland.lua" =
          if cfg.overrideMain != null
          then {
            source = luaFile cfg.overrideMain;
            force = true;
          }
          else {
            source = luaFile ''
              -- Hyprland starts from this file only when started without -c or HYPRLAND_CONFIG.
              -- hyde.lua then loads this file again as its user layer, so stop here instead of running it twice.
              if not hyde then
                dofile((os.getenv("XDG_DATA_HOME") or os.getenv("HOME") .. "/.local/share") .. "/hypr/hyde.lua")
                return
              end

              ${lib.optionalString cfg.systemd.enable systemdActivation}
              ${cfg.extraConfig}
            '';
            force = true;
          };
      }
    ];

    systemd.user.targets.hyprland-session = lib.mkIf cfg.systemd.enable {
      Unit = {
        Description = "Hyprland compositor session";
        Documentation = ["man:systemd.special(7)"];
        BindsTo = ["graphical-session.target"];
        Wants =
          [
            "graphical-session-pre.target"
          ]
          ++ lib.optional cfg.systemd.enableXdgAutostart "xdg-desktop-autostart.target";
        After = ["graphical-session-pre.target"];
        Before = lib.mkIf cfg.systemd.enableXdgAutostart ["xdg-desktop-autostart.target"];
      };
    };
  };
}
