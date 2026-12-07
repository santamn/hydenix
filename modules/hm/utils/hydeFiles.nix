{
  lib,
  pkgs,
}: attrs: paths:
lib.genAttrs paths (path:
    {
      source = "${pkgs.hyde}/Configs/${path}";
      force = true;
    }
    // attrs)
