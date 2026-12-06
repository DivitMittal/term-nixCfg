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

    appearance = lib.mkOption {
      type = with lib.types; attrsOf (oneOf [bool int float str]);
      default = {
        darkThemeID = "static-noir";
        lightThemeID = "merino-light";
        interfaceStyle = "useTheme";
        terminalFontName = "CaskaydiaCove Nerd Font Mono";
        terminalFontPointSize = 20;
        paneDensity = "compact";
        sidebarPosition = "right";
        tabStyle = "vertical";
        tabIconTintMode = "off";
        toolbarBehavior = "alwaysShow";
        usesPaneGlass = false;
        inactivePaneFadeMode = "both";
      };
      description = ''
        Rex.app appearance, written as `Workspace.<name>` keys in the
        `com.superlogical.rex` user defaults domain. Rex's Lua `rex.set` does not
        know these settings yet, so they are managed through macOS defaults.
      '';
    };

    hosts = lib.mkOption {
      type = lib.types.attrsOf (lib.types.submodule {
        options = {
          endpoints = lib.mkOption {
            type = with lib.types; coercedTo str lib.singleton (nonEmptyListOf str);
            description = "Endpoints tried in order, e.g. `ssh://[user@]host[:port]` or `unix:///path`.";
          };
          icon = lib.mkOption {
            type = with lib.types; nullOr str;
            default = null;
            description = "Icon shown next to the host.";
          };
        };
      });
      default = {};
      example = lib.literalExpression ''{ T1.endpoints = "ssh://T1"; }'';
      description = ''
        Remote Rex servers, declared with `rex.host` in init.lua. The attribute
        name is the label used with `rex -S <label>`.
      '';
    };

    agentConfig = lib.mkOption {
      type = lib.types.lines;
      default = "";
      description = "Optional agent integration Lua appended to the Rex client configuration.";
    };
  };

  config = lib.mkIf (cfg.enable && pkgs.stdenv.hostPlatform.isDarwin) {
    home.packages = [cfg.package];

    targets.darwin.defaults."com.superlogical.rex" =
      lib.mapAttrs' (name: lib.nameValuePair "Workspace.${name}") cfg.appearance;

    xdg.configFile."rex/init.lua".text = lib.concatStringsSep "\n" [
      (builtins.readFile ./emulators/rex/init.lua)
      (lib.concatMapAttrsStringSep "\n" (label: host: "rex.host ${lib.generators.toLua {} ({
          inherit label;
          inherit (host) endpoints;
        }
        // lib.optionalAttrs (host.icon != null) {inherit (host) icon;})}")
      cfg.hosts)
      cfg.agentConfig
    ];
  };
}
