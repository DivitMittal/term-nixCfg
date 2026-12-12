{
  stdenvNoCC,
  lib,
  sources,
  ...
}: let
  arch = stdenvNoCC.hostPlatform.parsed.cpu.name;
in
  stdenvNoCC.mkDerivation {
    pname = "axel";
    inherit (sources."axel-darwin-${arch}") version src;

    sourceRoot = ".";
    dontFixup = true;
    installPhase = ''
      runHook preInstall
      install -Dm755 axel "$out/bin/axel"
      runHook postInstall
    '';

    meta = {
      description = "Agent orchestration for Rex";
      homepage = "https://github.com/lgalabru/axel";
      license = lib.licenses.asl20;
      platforms = lib.platforms.darwin;
      maintainers = with lib.maintainers; [DivitMittal];
      sourceProvenance = [lib.sourceTypes.binaryNativeCode];
      mainProgram = "axel";
    };
  }
