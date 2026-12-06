{
  pkgs,
  # Standalone icon/cursor theme packages, keyed by the directory name their bundled tarball unpacks to
  sharedAssets,
}: {
  name,
  # used through `args`, see `pkg` below
  # deadnix: skip
  src,
  branch ? null,
  meta,
} @ args: let
  # Replace bundled copies of shared assets with symlinks so both providers resolve to one store path
  relinkShared = pkgs.lib.concatMapStringsSep "\n" (assetName: ''
    if [ -e "$out/share/icons/${assetName}" ]; then
      echo "Using the standalone ${assetName} package instead of the bundled copy"
      rm -rf "$out/share/icons/${assetName}"
      ln -s "${sharedAssets.${assetName}}/share/icons/${assetName}" "$out/share/icons/${assetName}"
    fi
  '') (builtins.attrNames sharedAssets);

  # The build recipe every theme shares; the per-theme attrs come straight from the caller
  buildAttrs = {
    pname = name;
    passthru.updateBranch = branch;
    version = "1.0.0";

    nativeBuildInputs = with pkgs; [
      gnutar
    ];

    dontPatchELF = true;
    dontRewriteSymlinks = true;
    dontDropIconThemeCache = true;

    installPhase = ''
      runHook preInstall

      mkdir -p $out/share/hyde/themes/"${name}" $out/share/themes $out/share/icons $out/share/fonts

      # Unpack the first archive of a kind into a directory; further arguments go to tar
      extractFirst() {
        local kind="$1" dest="$2" archive
        shift 2
        for archive in ./Source/arcs/"$kind"_* ./Source/"$kind"_*; do
          if [ -f "$archive" ]; then
            echo "Installing $kind archive: $archive"
            tar -xf "$archive" "$@" -C "$dest"
            return
          fi
        done
      }

      cp -r Configs/.config/hyde/themes/"${name}"/. $out/share/hyde/themes/"${name}"/

      rm -f $out/share/hyde/themes/"${name}"/wall.set $out/share/hyde/themes/"${name}"/wall.*.png

      extractFirst Gtk $out/share/themes

      extractFirst Icon $out/share/icons --skip-old-files
      # Some icon archives ship relative links whose target they leave out
      find $out/share/icons -xtype l ! -lname '/*' -delete

      extractFirst Cursor $out/share/icons --skip-old-files

      ${relinkShared}

      extractFirst Font $out/share/fonts || echo "Warning: Failed to extract the font archive. Skipping."

      runHook postInstall
    '';

    meta = with pkgs.lib;
      {
        license = licenses.mit;
        platforms = platforms.all;
      }
      // meta;
  };

  # The theme package combines its HyDE config with the GTK, icon, cursor, and font archives it ships.
  # `src` must be passed via `args` instead of using `inherit src` here: nix-update rewrites `rev` and `sha256` in whichever file defines `src`, which must be the theme file rather than this helper.
  # `branch` is dropped because only the updater needs it, and having it as a derivation attr would change the hash of every theme that sets it.
  pkg = pkgs.stdenv.mkDerivation (builtins.removeAttrs args ["branch"] // buildAttrs);
in
  pkg
