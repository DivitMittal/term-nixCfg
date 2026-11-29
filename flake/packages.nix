{
  perSystem = {
    pkgs,
    lib,
    system,
    ...
  }: let
    # Re-instantiate the selected nixpkgs (unstable or 26.05-darwin) so the
    # unfree binary packages below evaluate under `nix flake check`.
    pkgs' = import pkgs.path {
      inherit system;
      config.allowUnfreePredicate = pkg: builtins.elem (lib.getName pkg) ["rex"];
    };
    sources = pkgs'.callPackage ../pkgs/_sources/generated.nix {};
  in {
    # macOS-only binary packages (pkgs/darwin/<name>/package.nix), mirroring
    # infra-nixCfg's customDarwin overlay layout.
    packages = lib.optionalAttrs pkgs.stdenv.hostPlatform.isDarwin (
      lib.packagesFromDirectoryRecursive {
        callPackage = lib.callPackageWith (pkgs' // {inherit sources;});
        directory = ../pkgs/darwin;
      }
    );
  };
}
