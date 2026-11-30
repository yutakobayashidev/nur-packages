{
  buildFHSEnv,
  fetchurl,
  lib,
  stdenv,
  stdenvNoCC,
}:

let
  version = "0.6.4";
  sources = {
    aarch64-linux = {
      arch = "arm64";
      hash = "sha256-xDzv0GDa5i7sExynZP77bkZzOcgatSdZm5bTI2TgMzk=";
    };
    x86_64-linux = {
      arch = "x64";
      hash = "sha256-etZp/32P0gMujDJO3CeeyxgoL2KOEaBr6rF7enS63oo=";
    };
  };
  source = sources.${stdenv.hostPlatform.system};
  beeper-cli-unwrapped = stdenvNoCC.mkDerivation {
    pname = "beeper-cli-unwrapped";
    inherit version;

    src = fetchurl {
      url = "https://github.com/beeper/cli/releases/download/v${version}/beeper-cli-${version}-linux-${source.arch}.tar.gz";
      inherit (source) hash;
    };

    sourceRoot = ".";
    dontStrip = true;

    installPhase = ''
      runHook preInstall

      install -Dm755 bin/beeper "$out/bin/beeper"

      runHook postInstall
    '';
  };
in
buildFHSEnv {
  name = "beeper-cli";
  runScript = "${beeper-cli-unwrapped}/bin/beeper";
  targetPkgs = pkgs: [ pkgs.glibc ];

  meta = {
    description = "Official CLI for Beeper Desktop and Beeper Server";
    homepage = "https://github.com/beeper/cli";
    license = lib.licenses.mit;
    mainProgram = "beeper-cli";
    platforms = builtins.attrNames sources;
    sourceProvenance = with lib.sourceTypes; [ binaryNativeCode ];
  };
}
