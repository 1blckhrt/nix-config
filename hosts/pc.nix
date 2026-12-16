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
    theme = colors.schemes.gruvbox-material-dark;
    modules = {
      nh.enable = true;
      neovim.enable = true;
      tmux.enable = true;
      zsh.enable = true;
      alacritty.enable = true;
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
        inherit (unstablePkgs) tack nixos-rebuild-ng;
      };
    };

    targets.genericLinux = {
      enable = true;
      gpu.nvidia = {
        enable = true;
        version = "595.112.07";
        sha256 = "sha256-Gjjs1Tii2mIypzMBhAY69Z6fyUbJCMylVb0HkJhIufA=";
      };
    };

    fonts.fontconfig.enable = true;

    manual.manpages.enable = false;
  };
}
