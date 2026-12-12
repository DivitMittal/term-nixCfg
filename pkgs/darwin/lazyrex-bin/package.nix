{
  stdenvNoCC,
  lib,
  sources,
  ...
}: let
  arch =
    if stdenvNoCC.hostPlatform.isAarch64
    then "arm64"
    else "amd64";
in
  stdenvNoCC.mkDerivation {
    pname = "lazyrex";
    inherit (sources."lazyrex-darwin-${arch}") version src;

    dontFixup = true;
    installPhase = ''
      runHook preInstall
      install -Dm755 lazyrex "$out/bin/lazyrex"
      runHook postInstall
    '';

    meta = {
      description = "Terminal UI for managing Rex sessions";
      homepage = "https://github.com/rbobillot/lazyrex";
      license = lib.licenses.asl20;
      platforms = lib.platforms.darwin;
      maintainers = with lib.maintainers; [DivitMittal];
      sourceProvenance = [lib.sourceTypes.binaryNativeCode];
      mainProgram = "lazyrex";
    };
  }
