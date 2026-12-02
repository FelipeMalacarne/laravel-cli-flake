{
  description = "Official Laravel CLI binaries packaged for Nix";

  inputs = {
    nixpkgs.url = "https://channels.nixos.org/nixpkgs-unstable/nixexprs.tar.zst";
    nixpkgs-darwin-intel.url = "https://channels.nixos.org/nixpkgs-26.05-darwin/nixexprs.tar.zst";
  };

  outputs =
    { nixpkgs, nixpkgs-darwin-intel, ... }:
    let
      release = builtins.fromJSON (builtins.readFile ./release.json);
      forSystems = nixpkgs.lib.genAttrs (builtins.attrNames release.platforms);
    in
    {
      packages = forSystems (
        system:
        let
          packageSet = if system == "x86_64-darwin" then nixpkgs-darwin-intel else nixpkgs;
          pkgs = packageSet.legacyPackages.${system};
          platform = release.platforms.${system};
          needsPatchelf = platform.target == "aarch64-unknown-linux-gnu";
          laravel-cli = pkgs.stdenvNoCC.mkDerivation {
            pname = "laravel-cli";
            inherit (release) version;

            src = pkgs.fetchurl {
              url = "https://github.com/laravel/cli-releases/releases/download/v${release.version}/laravel-cli-${platform.target}.tar.xz";
              inherit (platform) hash;
            };

            nativeBuildInputs = pkgs.lib.optionals needsPatchelf [ pkgs.autoPatchelfHook ];
            buildInputs = pkgs.lib.optionals needsPatchelf [ pkgs.stdenv.cc.cc.lib ];

            dontBuild = true;
            dontStrip = true;

            installPhase = ''
              runHook preInstall
              install -Dm755 laravel "$out/bin/laravel"
              install -Dm644 LICENSE.md "$out/share/licenses/laravel-cli/LICENSE.md"
              runHook postInstall
            '';

            meta = {
              description = "Laravel CLI for creating and developing Laravel applications";
              homepage = "https://github.com/laravel/cli-releases";
              license = pkgs.lib.licenses.mit;
              mainProgram = "laravel";
              platforms = builtins.attrNames release.platforms;
            };
          };
        in
        {
          inherit laravel-cli;
          default = laravel-cli;
        }
      );
    };
}
