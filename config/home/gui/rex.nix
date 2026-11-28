{
  config,
  lib,
  pkgs,
  ...
}: {
  options.termNixCfg.rex.agentConfig = lib.mkOption {
    type = lib.types.lines;
    default = "";
    description = "Optional agent integration Lua appended to the Rex client configuration.";
  };

  config = lib.mkIf pkgs.stdenv.hostPlatform.isDarwin {
    xdg.configFile."rex/init.lua".text = lib.concatStringsSep "\n" [
      (builtins.readFile ./emulators/rex/init.lua)
      config.termNixCfg.rex.agentConfig
    ];
  };
}
