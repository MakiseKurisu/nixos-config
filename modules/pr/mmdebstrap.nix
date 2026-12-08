{
  config,
  lib,
  pkgs,
  inputs,
  ...
}:

{
  nixpkgs.overlays = [
    (final: prev: {
      pr-mmdebstrap = import inputs.pr-mmdebstrap {
        system = pkgs.stdenv.hostPlatform.system;
        config.allowUnfree = true;
      };
    })
  ];
  imports = [
    "${inputs.pr-mmdebstrap}/nixos/modules/programs/apt.nix"
  ];
}
# example:
# environment = {
#   systemPackages = with pkgs; [
#     pr-mmdebstrap.mmdebstrap
#   ];
# };
# programs = {
#   apt = {
#     enable = false;
#     package = pkgs.pr-mmdebstrap.apt;
#     keyringPackages = with pkgs; [
#       pr-mmdebstrap.debian-archive-keyring
#     ];
#   };
# };
