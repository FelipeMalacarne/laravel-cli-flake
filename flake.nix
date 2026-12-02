{
  description = "Official Laravel CLI binaries packaged for Nix";

  inputs = {
    nixpkgs.url = "https://channels.nixos.org/nixpkgs-unstable/nixexprs.tar.zst";
    nixpkgs-darwin-intel.url = "https://channels.nixos.org/nixpkgs-26.05-darwin/nixexprs.tar.zst";
  };

  outputs =
    { self, nixpkgs, nixpkgs-darwin-intel, ... }:
    let
      release = builtins.fromJSON (builtins.readFile ./release.json);
      forSystems = nixpkgs.lib.genAttrs (builtins.attrNames release.platforms);
    in
    {
      overlays.default = final: _prev: {
        laravel-cli = final.callPackage ./package.nix { };
      };

      packages = forSystems (
        system:
        let
          packageSet = if system == "x86_64-darwin" then nixpkgs-darwin-intel else nixpkgs;
          pkgs = import packageSet {
            inherit system;
            overlays = [ self.overlays.default ];
          };
        in
        {
          inherit (pkgs) laravel-cli;
          default = pkgs.laravel-cli;
        }
      );
    };
}
