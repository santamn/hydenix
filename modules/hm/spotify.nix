{
  config,
  lib,
  pkgs,
  ...
}: let
  cfg = config.hydenix.hm.spotify;
  hydeFiles = import ./utils/hydeFiles.nix {inherit lib pkgs;};

  # spicetify rewrites Spotify's Apps directory in place, so it lives here instead of in the store
  spotifyDir = "${config.xdg.stateHome}/hyde/spotify";

  spotify = pkgs.spotify.overrideAttrs (old: {
    postFixup =
      (old.postFixup or "")
      + ''
        mv $out/share/spotify/Apps $out/share/spotify-apps
        ln -s ${spotifyDir}/Apps $out/share/spotify/Apps

        # HyDE and spicetify look for a process named spotify, but the wrapper runs .spotify-wrapped
        mv $out/share/spotify/spotify $out/bin/spotify
        mv $out/share/spotify/.spotify-wrapped $out/share/spotify/spotify
        substituteInPlace $out/bin/spotify --replace-fail .spotify-wrapped spotify
      '';
  });
in {
  options.hydenix.hm.spotify = {
    enable = lib.mkOption {
      type = lib.types.bool;
      default = config.hydenix.hm.enable;
      description = "Enable spotify module";
    };
  };

  config = lib.mkIf cfg.enable {
    home.packages = [
      spotify
      pkgs.spicetify-cli # `hyde-shell wallbash spotify --reset` and later theme switches color Spotify with it
    ];

    home.file = hydeFiles {} [
      ".config/spotify-flags.conf"
      ".config/electron-flags.conf"
    ];

    # after setTheme, so that spicetify applies the colors of the active theme
    home.activation.setSpotifyApps = lib.hm.dag.entryAfter ["mutableFileGeneration" "setTheme"] ''
      if [[ "$(readlink ${spotifyDir}/spotify)" != ${spotify}/bin/spotify ]]; then
        # spicetify unpacks xpui.spa into this directory; `spicetify restore` removes it
        if [[ -d ${spotifyDir}/Apps/xpui ]]; then patched=1; else patched=; fi
        run mkdir -p ${spotifyDir}
        run rm -rf ${spotifyDir}/Apps
        run cp -r --no-preserve=mode ${spotify}/share/spotify-apps ${spotifyDir}/Apps
        run ln -sfn ${spotify}/share/spotify/v8_context_snapshot.bin ${spotifyDir}/v8_context_snapshot.bin
        if [[ -n $patched ]]; then
          run ${lib.getExe pkgs.spicetify-cli} -n backup apply || warnEcho "Spotify keeps its own colors until you run: hyde-shell wallbash spotify --reset"
        fi
        run ln -sfn ${spotify}/bin/spotify ${spotifyDir}/spotify
      fi
    '';
  };
}
