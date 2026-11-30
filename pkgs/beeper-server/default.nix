{
  lib,
  stdenvNoCC,
  fetchurl,
  autoPatchelfHook,
  stdenv,
}:

stdenvNoCC.mkDerivation rec {
  pname = "beeper-server";
  version = "4.3.373";

  src = fetchurl {
    url = "https://beeper-desktop.download.beeper.com/builds/beeper-server-nightly-${version}-linux-x64.tar.gz";
    hash = "sha512-tcAuqp0nTByLsDYqbBrkozz36mPFblSUE3O/8jXpCbwTgIurLBYNBJ6Uuv/b3FqzmWImaemlOr6qCD/GyOdLcg==";
  };

  # The nightly tarball wraps the binary in a versioned directory.
  sourceRoot = "beeper-server-nightly-${version}-linux-x64";

  nativeBuildInputs = [ autoPatchelfHook ];
  buildInputs = [ stdenv.cc.cc.lib ];
  dontStrip = true;

  installPhase = ''
    runHook preInstall
    install -Dm755 beeper-server "$out/bin/beeper-server"
    runHook postInstall
  '';

  meta = {
    description = "Headless Beeper Client API server (nightly)";
    homepage = "https://github.com/beeper/cli";
    license = lib.licenses.unfree;
    platforms = [ "x86_64-linux" ];
    mainProgram = "beeper-server";
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
  };
}
