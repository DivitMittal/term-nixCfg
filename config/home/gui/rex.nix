{
  config,
  lib,
  pkgs,
  ...
}: let
  cfg = config.termNixCfg.rex;
  sources = pkgs.callPackage ../../../pkgs/_sources/generated.nix {};

  # Amber specs are mixed Lua tables (`{ "owner/repo", main = ... }`), which
  # lib.generators.toLua cannot express, so the positional name is spliced in.
  amberSpec = spec:
    if builtins.isString spec
    then lib.generators.toLua {} spec
    else let
      rest = removeAttrs spec ["name"];
      fields = lib.mapAttrsToList (k: v: "${k} = ${lib.generators.toLua {} v}") rest;
    in "{ ${lib.concatStringsSep ", " ([(lib.generators.toLua {} spec.name)] ++ fields)} }";

  amberConfig = lib.optionalString cfg.amber.enable ''
    -- ── amber: plugin manager (https://rawnly.github.io/amber/) ────────────
    local amber = dofile("${cfg.amber.package}/libexec/amber.lua")
    amber.setup({
      plugins = {
    ${lib.concatMapStrings (s: "    ${amberSpec s},\n") cfg.amber.plugins}  },
    ${cfg.amber.extraSetup}})
  '';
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

    axel = {
      enable = lib.mkEnableOption "Axel agent orchestration for Rex" // {default = true;};
      package = lib.mkOption {
        type = lib.types.package;
        default = pkgs.callPackage ../../../pkgs/darwin/axel-bin/package.nix {inherit sources;};
        defaultText = lib.literalExpression "pkgs/darwin/axel-bin";
        description = "Axel CLI package.";
      };
    };

    lazyrex = {
      enable = lib.mkEnableOption "lazyrex, a terminal UI for Rex" // {default = true;};
      package = lib.mkOption {
        type = lib.types.package;
        default = pkgs.callPackage ../../../pkgs/darwin/lazyrex-bin/package.nix {inherit sources;};
        defaultText = lib.literalExpression "pkgs/darwin/lazyrex-bin";
        description = "lazyrex CLI package.";
      };
    };

    amber = {
      enable = lib.mkEnableOption "amber, the Rex plugin manager" // {default = true;};

      package = lib.mkOption {
        type = lib.types.package;
        default = pkgs.callPackage ../../../pkgs/darwin/amber-bin/package.nix {inherit sources;};
        defaultText = lib.literalExpression "pkgs/darwin/amber-bin";
        description = "amber package (Lua library in libexec/, CLI in bin/).";
      };

      plugins = lib.mkOption {
        type = with lib.types; listOf (either str (attrsOf anything));
        default = [];
        example = lib.literalExpression ''
          [
            "alice/rex-projects"
            {
              name = "rawnly/smart-splits-backend-rex";
              main = "smart-splits-rex";
              opts.resize_amount = 3;
            }
          ]
        '';
        description = ''
          amber plugin specs. A string is `owner/repo`; an attrset takes the
          repo as `name` plus any amber spec option (`main`, `opts`, `version`,
          `path`, `enabled`, `subdir`, `build`). Run `amber install` after
          changing this; config load never installs.
        '';
      };

      extraSetup = lib.mkOption {
        type = lib.types.lines;
        default = "";
        example = ''actions = { { import = "actions" } },'';
        description = "Extra Lua fields inserted into the `amber.setup` table.";
      };
    };

    agentConfig = lib.mkOption {
      type = lib.types.lines;
      default = "";
      description = "Optional agent integration Lua appended to the Rex client configuration.";
    };
  };

  config = lib.mkIf (cfg.enable && pkgs.stdenv.hostPlatform.isDarwin) {
    home.packages =
      [cfg.package]
      ++ lib.optional cfg.amber.enable cfg.amber.package
      ++ lib.optional cfg.axel.enable cfg.axel.package
      ++ lib.optional cfg.lazyrex.enable cfg.lazyrex.package;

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
      amberConfig
      cfg.agentConfig
    ];
  };
}
