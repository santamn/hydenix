{
  config,
  lib,
  pkgs,
  ...
}: let
  cfg = config.hydenix.hm.editors;
  hydeFiles = import ./utils/hydeFiles.nix {inherit lib pkgs;};
in {
  options.hydenix.hm.editors = {
    enable = lib.mkOption {
      type = lib.types.bool;
      default = config.hydenix.hm.enable;
      description = "Enable text editors module";
    };

    vscode = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = true;
        description = "Enable vscode";
      };

      wallbash = lib.mkOption {
        type = lib.types.bool;
        default = true;
        description = "Enable wallbash extension for vscode";
      };
    };

    neovim = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Enable neovim";
    };

    vim = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Enable vim";
    };

    default = lib.mkOption {
      type = lib.types.str;
      default = "code";
      description = "Default text editor";
    };
  };

  config = lib.mkIf cfg.enable {
    home.packages = with pkgs; [
      (lib.mkIf cfg.vim vim) # terminal text editor
      (lib.mkIf cfg.neovim neovim) # terminal text editor
    ];

    programs.vscode = lib.mkIf cfg.vscode.enable {
      enable = true;
      package = pkgs.vscode.fhs;
      mutableExtensionsDir = true;
    };

    xdg.mimeApps.defaultApplications = lib.genAttrs [
      "text/plain"
      "application/x-shellscript"
      "text/css"
      "application/javascript"
      "application/json"
      "application/xml"
      "text/x-python"
      "text/x-java-source"
      "text/x-c++src"
      "text/x-csrc"
      "text/x-go"
      "text/x-typescript"
      "text/markdown"
    ] (_: ["${cfg.default}.desktop"]);

    home.file = lib.mkMerge [
      (lib.mkIf cfg.vscode.enable (
        # Editor flags
        hydeFiles {} [
          ".config/code-flags.conf"
          ".config/codium-flags.conf"
        ]
        # VS Code settings
        // hydeFiles {mutable = true;} [
          ".config/Code - OSS/User/settings.json"
          ".config/Code/User/settings.json"
          ".config/VSCodium/User/settings.json"
        ]
      ))
      (lib.mkIf cfg.vscode.wallbash {
        # Link the wallbash extension
        ".vscode/extensions/thehydeproject.wallbash" = {
          source = "${pkgs.code-wallbash}/share/vscode/extensions/thehydeproject.wallbash";
          recursive = true;
          mutable = true;
          force = true;
        };
      })

      (lib.mkIf (cfg.vim || cfg.neovim) (
        hydeFiles {mutable = true;} [".config/vim/colors/wallbash.vim"]
        // hydeFiles {} [
          ".config/vim/hyde.vim"
          ".config/vim/vimrc"
        ]
      ))
    ];

    home.sessionVariables = {
      EDITOR = cfg.default;
      VISUAL = cfg.default;
    };
  };
}
