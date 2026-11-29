{
  stdenvNoCC,
  lib,
  sources,
  _7zz,
  ...
}:
stdenvNoCC.mkDerivation (_finalAttrs: {
  pname = "rex";
  inherit (sources.rex) version src;

  nativeBuildInputs = [_7zz];

  # 7zz writes HFS xattrs out as `file:com.apple.*` siblings, which break the
  # bundle's sealed resources
  unpackPhase = ''
    7zz x -snld $src
    find . -name '*:com.apple.*' -delete
  '';

  sourceRoot = "Rex/Rex.app";

  # Signed universal (x86_64 + arm64) binaries; fixup would invalidate the signature
  dontFixup = true;

  installPhase = ''
    runHook preInstall

    mkdir -p "$out/Applications/Rex.app" "$out/bin"
    cp -R . "$out/Applications/Rex.app"

    # Bundled server/CLI binary (Contents/Helpers/Rex Server.rex)
    ln -s "$out/Applications/Rex.app/Contents/Helpers/Rex Server.rex/Contents/MacOS/rex" "$out/bin/rex"

    runHook postInstall
  '';

  meta = {
    description = "Rex terminal emulator by Superlogical (preview channel)";
    homepage = "https://superlogical.com";
    license = lib.licenses.unfree;
    platforms = lib.platforms.darwin;
    maintainers = with lib.maintainers; [DivitMittal];
    sourceProvenance = with lib.sourceTypes; [binaryNativeCode];
    mainProgram = "rex";
  };
})
