{
  description = "Official Laravel CLI binaries packaged for Nix";

  inputs = {
    nixpkgs.url = "https://channels.nixos.org/nixpkgs-unstable/nixexprs.tar.zst";
    nixpkgs-darwin-intel.url = "https://channels.nixos.org/nixpkgs-26.05-darwin/nixexprs.tar.zst";

    flake-parts = {
      url = "github:hercules-ci/flake-parts";
      inputs.nixpkgs-lib.follows = "nixpkgs";
    };
  };

  outputs =
    inputs:
    let
      release = builtins.fromJSON (builtins.readFile ./release.json);
    in
    inputs.flake-parts.lib.mkFlake { inherit inputs; } {
      systems = builtins.attrNames release.platforms;

      flake.overlays.default = final: _prev: {
        laravel-cli = final.callPackage ./package.nix { };
      };

      perSystem =
        { pkgs, system, ... }:
        let
          nixpkgs = if system == "x86_64-darwin" then inputs.nixpkgs-darwin-intel else inputs.nixpkgs;
        in
        {
          _module.args.pkgs = import nixpkgs {
            inherit system;
            overlays = [ inputs.self.overlays.default ];
          };

          packages = {
            inherit (pkgs) laravel-cli;
            default = pkgs.laravel-cli;
          };

          formatter = pkgs.nixfmt;
        };
    };
}
