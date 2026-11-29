{
  config,
  lib,
  pkgs,
  termInputs,
  ...
}: let
  koluPkgs = termInputs.kolu.packages.${pkgs.stdenvNoCC.hostPlatform.system} or null;
  stateDir = "${config.xdg.configHome}/kolu";
in {
  # Upstream kolu doesn't publish every system (no x86_64-darwin); its HM module
  # indexes self.packages.${system} unconditionally, so only enable where it exists.
  services.kolu = lib.mkIf (koluPkgs != null) {
    enable = true;
    # kolu isn't in nixpkgs. Pull the binary from the flake input. Use termInputs
    # (not inputs) so infra-nixCfg's extraSpecialArgs.inputs doesn't shadow it.
    package = koluPkgs.koluBin;
  };

  # koluBin exits when KOLU_STATE_DIR is unset. The packaged wrapper supplies
  # the fallback, but the service execs this raw binary, so the service must
  # supply it itself. Without it the unit restart-loops.
  systemd.user.services.kolu.Service.Environment = lib.mkIf (koluPkgs != null) ["KOLU_STATE_DIR=${stateDir}"];
  launchd.agents.kolu.config.EnvironmentVariables.KOLU_STATE_DIR = lib.mkIf (koluPkgs != null) stateDir;
}
