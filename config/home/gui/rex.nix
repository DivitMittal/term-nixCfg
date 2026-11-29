{
  config,
  lib,
  pkgs,
  ...
}: let
  cfg = config.termNixCfg.rex;
  sources = pkgs.callPackage ../../../pkgs/_sources/generated.nix {};
in {
  options.termNixCfg.rex = {
    enable = lib.mkEnableOption "the Rex terminal (app + config)" // {default = true;};

    package = lib.mkOption {
      type = lib.types.package;
      default = pkgs.callPackage ../../../pkgs/darwin/rex-bin/package.nix {inherit sources;};
      defaultText = lib.literalExpression "pkgs/darwin/rex-bin";
      description = "Rex package; Rex.app is linked via home-manager's darwin app linking.";
    };

    agentConfig = lib.mkOption {
      type = lib.types.lines;
      default = "";
      description = "Optional agent integration Lua appended to the Rex client configuration.";
    };
  };

  config = lib.mkIf (cfg.enable && pkgs.stdenv.hostPlatform.isDarwin) {
    home.packages = [cfg.package];

    xdg.configFile."rex/init.lua".text = lib.concatStringsSep "\n" [
      (builtins.readFile ./emulators/rex/init.lua)
      cfg.agentConfig
    ];
  };
}
