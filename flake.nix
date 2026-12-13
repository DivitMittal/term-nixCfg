{
  description = "term-nixCfg's flake";

  outputs = inputs: let
    inherit (inputs.flake-parts.lib) mkFlake;
    isX86Darwin = system: system == "x86_64-darwin";
  in
    mkFlake {inherit inputs;} ({inputs, ...}: {
      systems = import inputs.systems;
      imports = [
        (inputs.import-tree ./flake)
        ./config
      ];
      perSystem = {system, ...}: {
        _module.args.pkgs =
          if isX86Darwin system
          then inputs."nixpkgs-2605".legacyPackages.${system}
          else inputs.nixpkgs.legacyPackages.${system};
      };
    });

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixpkgs-unstable";
    "nixpkgs-2605".url = "github:NixOS/nixpkgs/nixpkgs-26.05-darwin";
    flake-parts.url = "github:hercules-ci/flake-parts";
    # nix-systems/default dropped x86_64-darwin in c29398b5; pin the last
    # revision that still lists it so lock bumps keep x86_64-darwin outputs.
    systems.url = "github:nix-systems/default/da67096a3b9bf56a91d16901293e51ba5b49a27e";
    devshell = {
      url = "github:numtide/devshell";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    treefmt-nix = {
      url = "github:numtide/treefmt-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    git-hooks = {
      url = "github:cachix/git-hooks.nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    actions-nix = {
      url = "github:nialov/actions.nix";
      inputs = {
        nixpkgs.follows = "nixpkgs";
        flake-parts.follows = "flake-parts";
        git-hooks.follows = "git-hooks";
      };
    };
    import-tree.url = "github:vic/import-tree";
    # tmux-fzf (sainnhe/tmux-fzf) is now vendored through pkgs/nvfetcher.toml
    # instead of a flake input — see pkgs/_sources/generated.nix and
    # config/home/multiplexers/tmux.nix (`sources.tmux-fzf.src`).
    # Kolu terminal multiplexer — supplies the services.kolu HM module + package
    # (see config/home/multiplexers/kolu.nix).
    kolu.url = "github:juspay/kolu";
    # WezTerm nightly for Linux (see config/home/gui/wezterm.nix). Its nixpkgs
    # isn't followed so builds match what upstream CI pushes to wezterm.cachix.
    wezterm.url = "github:wez/wezterm?dir=nix";
    infra-nixCfg = {
      url = "github:DivitMittal/infra-nixCfg";
      flake = false;
    };
  };
}
