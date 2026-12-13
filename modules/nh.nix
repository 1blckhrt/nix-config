{
  pkgs,
  lib,
  config,
  ...
}:
let
  cfg = config.modules.nh;
  flakeDir = "${config.home.homeDirectory}/nix-config";
  rebuildHomeScript = pkgs.writeShellScriptBin "switch" ''
    if [ -z "$1" ]; then
      echo "Error: Please specify a configuration name (e.g., laptop, pc)"
      exit 1
    fi

    cd ${flakeDir} || exit
    git add .
    nh home switch ${flakeDir} -c "$1"
  '';
in
{
  options.modules.nh = {
    enable = lib.mkEnableOption "nh";
  };
  config = lib.mkIf cfg.enable {
    programs.nh = {
      enable = true;
      homeFlake = flakeDir;
      clean = {
        enable = true;
        dates = "weekly";
        extraArgs = "--keep 5 --keep-since 3d";
      };
    };

    home.packages = [
      rebuildHomeScript
    ];
  };
}
