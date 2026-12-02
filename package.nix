{
  lib,
  stdenv,
  stdenvNoCC,
  fetchurl,
  autoPatchelfHook,
}:
let
  release = lib.importJSON ./release.json;
  platform = release.platforms.${stdenv.hostPlatform.system};
  needsPatchelf = platform.target == "aarch64-unknown-linux-gnu";
in
stdenvNoCC.mkDerivation {
  pname = "laravel-cli";
  inherit (release) version;

  src = fetchurl {
    url = "https://github.com/laravel/cli-releases/releases/download/v${release.version}/laravel-cli-${platform.target}.tar.xz";
    inherit (platform) hash;
  };

  nativeBuildInputs = lib.optionals needsPatchelf [ autoPatchelfHook ];
  buildInputs = lib.optionals needsPatchelf [ stdenv.cc.cc.lib ];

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
    license = lib.licenses.mit;
    mainProgram = "laravel";
    platforms = builtins.attrNames release.platforms;
  };
}
