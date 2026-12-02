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
      inherit (inputs) nixpkgs nixpkgs-darwin-intel;
      release = nixpkgs.lib.importJSON ./release.json;

      overlay = final: _prev: {
        laravel-cli = final.callPackage ./package.nix { };
      };
    in
    inputs.flake-parts.lib.mkFlake { inherit inputs; } {
      systems = builtins.attrNames release.platforms;

      flake.overlays.default = overlay;

      perSystem =
        { pkgs, system, ... }:
        {
          _module.args.pkgs =
            let
              source = if system == "x86_64-darwin" then nixpkgs-darwin-intel else nixpkgs;
            in
            import source {
              inherit system;
              overlays = [ overlay ];
            };

          packages = {
            inherit (pkgs) laravel-cli;
            default = pkgs.laravel-cli;
          };

          formatter = pkgs.nixfmt;
        };
    };
}
