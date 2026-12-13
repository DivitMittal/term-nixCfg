{
  pkgs,
  lib,
  ...
}: let
  # herdr-core (`hc`) keeps programs and coding agents running in terminals
  # that outlive the viewer; it draws nothing itself (https://github.com/herdrdev/herdr-core).
  # nixpkgs builds it for x86_64-linux, aarch64-linux and aarch64-darwin only,
  # and the 26.05-darwin channel used for x86_64-darwin doesn't carry it yet.
  hcAvailable = pkgs ? herdr-core && lib.meta.availableOn pkgs.stdenv.hostPlatform pkgs.herdr-core;
in {
  home.packages = lib.optionals hcAvailable [pkgs.herdr-core];
}
