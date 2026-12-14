{
  pkgs,
  lib,
  ...
}: let
  sources = pkgs.callPackage ../../../../pkgs/_sources/generated.nix {};
  inherit (pkgs.stdenvNoCC) hostPlatform;

  # herdr-core (`hc`) keeps programs and coding agents running in terminals
  # that outlive the viewer; it draws nothing itself (https://github.com/herdrdev/herdr-core).
  # nixpkgs builds it for x86_64-linux, aarch64-linux and aarch64-darwin.
  # x86_64-darwin (which uses the 26.05-darwin channel here) takes the signed
  # upstream release archive, tracked by nvfetcher (pkgs/nvfetcher.toml).
  herdrCoreBin = let
    source =
      sources.herdr-core-macos-x86_64
      or (throw "herdr-core: no nvfetcher source for x86_64-darwin; run `pkgs-update` in the devshell and commit pkgs/_sources");
  in
    pkgs.stdenvNoCC.mkDerivation {
      pname = "herdr-core";
      inherit (source) version src;
      sourceRoot = ".";
      # Signed binaries; fixup would invalidate the signature.
      dontFixup = true;
      installPhase = ''
        runHook preInstall
        mkdir -p $out/bin
        # Signed release builds ship the Herdr Core.app bundle, which hc uses
        # for macOS privacy access; run it from the bundle when present.
        if [ -d "Herdr Core.app" ]; then
          mkdir -p $out/Applications
          cp -R "Herdr Core.app" $out/Applications/
          ln -s "$out/Applications/Herdr Core.app/Contents/MacOS/herdr-core" $out/bin/herdr-core
        else
          install -Dm755 herdr-core $out/bin/herdr-core
        fi
        ln -s herdr-core $out/bin/hc
        install -Dm644 LICENSE THIRD-PARTY-NOTICES -t $out/share/licenses/herdr-core
        runHook postInstall
      '';
      meta = {
        description = "Persistent terminal and coding agent backend for Herdr";
        homepage = "https://github.com/herdrdev/herdr-core";
        license = with lib.licenses; [asl20 mit];
        mainProgram = "hc";
        platforms = ["x86_64-darwin"];
      };
    };

  herdrCore =
    if hostPlatform.system == "x86_64-darwin"
    then herdrCoreBin
    else pkgs.herdr-core;
in {
  home.packages = lib.optionals (lib.meta.availableOn hostPlatform herdrCore) [herdrCore];
}
