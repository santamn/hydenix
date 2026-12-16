{
  config,
  pkgs,
  lib,
  ...
}: {
  name,
  dir,
  activation,
  extraNames ? [],
}: let
  hyprCfg = config.hydenix.hm.hyprland;
  cfg = hyprCfg.${name};

  presets = map lib.toLower ((import ../presets.nix).${name} ++ extraNames ++ lib.attrNames cfg.overrides);
in {
  config = lib.mkIf (hyprCfg.enable && cfg.enable) {
    assertions = [
      {
        assertion = lib.elem (lib.toLower cfg.active) presets;
        message = "hydenix.hm.hyprland.${name}.active: unknown name \"${cfg.active}\"; use one of ${lib.concatStringsSep ", " presets}";
      }
      {
        # HyDE loads the preset with Lua's require, which reads a dot as a directory separator
        assertion = lib.all (preset: builtins.match "[^./]+" preset != null) (lib.attrNames cfg.overrides);
        message = "hydenix.hm.hyprland.${name}.overrides: names must not contain '.' or '/'";
      }
    ];

    home.file =
      lib.mapAttrs' (preset: text:
        lib.nameValuePair "${dir}/${preset}.lua" {
          inherit text;
          force = true;
        })
      cfg.overrides;

    home.activation.${activation} = lib.hm.dag.entryAfter ["mutableFileGeneration"] ''
      run ${pkgs.hyde}/Configs/.local/bin/hyde-shell ${name} --set ${lib.escapeShellArg cfg.active}
    '';
  };
}
