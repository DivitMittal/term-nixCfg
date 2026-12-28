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
  # Disabled by default on every host. Opt in per host in the consumer with
  # `services.kolu.enable = true;`. Upstream doesn't publish every system (no
  # x86_64-darwin), so the package is only set where it exists.
  services.kolu = lib.mkIf (koluPkgs != null) {
    enable = lib.mkDefault false;
    # kolu isn't in nixpkgs. Pull the binary from the flake input. Use termInputs
    # (not inputs) so infra-nixCfg's extraSpecialArgs.inputs doesn't shadow it.
    package = koluPkgs.koluBin;
  };

  # koluBin exits when KOLU_STATE_DIR is unset. The packaged wrapper supplies
  # the fallback, but the service execs this raw binary, so the service must
  # supply it itself. Without it the unit restart-loops. Gated on enable so a
  # disabled kolu doesn't leave behind a unit holding only this variable.
  systemd.user.services.kolu = lib.mkIf config.services.kolu.enable {
    Service.Environment = ["KOLU_STATE_DIR=${stateDir}"];
  };
  launchd.agents.kolu = lib.mkIf config.services.kolu.enable {
    config.EnvironmentVariables.KOLU_STATE_DIR = stateDir;
  };
}
