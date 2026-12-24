{
  pkgs,
  unstablePkgs,
  lib,
  ...
}:
let
  colors = import ../modules/colors.nix;
in
{
  imports = [
    ../modules
  ];

  options.theme = lib.mkOption {
    type = lib.types.attrs;
    description = "The active Base16 theme palette";
  };

  config = {
    theme = colors.schemes.github-dark;
    modules = {
      nh.enable = true;
      neovim.enable = true;
      tmux.enable = true;
      zsh.enable = true;
      alacritty.enable = true;
      sway.enable = true;
    };

    programs.home-manager.enable = true;

    nix = {
      package = unstablePkgs.lixPackageSets.latest.lix;
      settings = {
        experimental-features = [
          "nix-command"
          "flakes"
        ];
      };
    };

    home = {
      sessionPath = [
        "$HOME/.local/bin"
        "$HOME/.nix-profile/bin"
      ];
      packages = builtins.attrValues {
        inherit (pkgs) fzf;
        inherit (pkgs.nerd-fonts) jetbrains-mono;
        inherit (unstablePkgs) tack;
      };
    };

    targets.genericLinux = {
      enable = true;
      gpu.nvidia = {
        enable = true;
      }
      // builtins.fromTOML (builtins.readFile ../data/nvidia.toml);
    };

    fonts.fontconfig.enable = true;

    manual.manpages.enable = false;
  };
}
