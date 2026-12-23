{ pkgs }:
{
  album-art = pkgs.callPackage ./album-art.nix { };
  song-detail = pkgs.callPackage ./song-detail.nix { };
  brightness-handler = pkgs.callPackage ./brightness-handler.nix { };
}
