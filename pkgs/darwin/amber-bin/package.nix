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
  cli = sources."amber-darwin-${arch}";
in
  stdenvNoCC.mkDerivation (_finalAttrs: {
    pname = "amber";
    inherit (sources.amber) src;
    version = lib.removePrefix "v" sources.amber.version;

    dontConfigure = true;
    dontBuild = true;
    # Prebuilt, signed release binary
    dontFixup = true;

    # Mirrors the upstream Homebrew formula: amber.lua defaults its CLI path to
    # `<dir>/bin/amber`, and the CLI finds the library next to its own binary.
    installPhase = ''
      runHook preInstall

      mkdir -p "$out/libexec/bin" "$out/bin"
      cp -R amber.lua amber types "$out/libexec/"
      install -m755 ${cli.src} "$out/libexec/bin/amber"
      ln -s "$out/libexec/bin/amber" "$out/bin/amber"

      runHook postInstall
    '';

    meta = {
      description = "Plugin manager for the Rex terminal, in the style of lazy.nvim";
      homepage = "https://rawnly.github.io/amber/";
      license = lib.licenses.asl20;
      platforms = lib.platforms.darwin;
      maintainers = with lib.maintainers; [DivitMittal];
      sourceProvenance = with lib.sourceTypes; [fromSource binaryNativeCode];
      mainProgram = "amber";
    };
  })
