{
  lib,
  rustPlatform,
  fetchFromGitHub,
  gh,
  git,
  makeWrapper,
}:
rustPlatform.buildRustPackage rec {
  pname = "rinkaku";
  version = "0.6.27";

  src = fetchFromGitHub {
    owner = "hiro-o918";
    repo = "rinkaku";
    rev = "v${version}";
    hash = "sha256-HxRhNPly4COdjbk8GM56yYRutUzQFV5nH2uuPJnL5qU=";
  };

  cargoHash = "sha256-LodmF+gCZMbM4/eOkMWs6pUa+9+l0IpLCpP8Cc5iPVA=";

  cargoBuildFlags = [ "-p rinkaku" ];
  cargoTestFlags = [ "--workspace" ];
  checkType = "debug";

  nativeBuildInputs = [ makeWrapper ];
  nativeCheckInputs = [ git ];

  postInstall = ''
    wrapProgram $out/bin/rinkaku \
      --set-default RINKAKU_UPDATE_CHECK 0 \
      --suffix PATH : ${lib.makeBinPath [
        gh
        git
      ]}
  '';

  meta = {
    description = "See the shape of a pull request before reading it";
    homepage = "https://github.com/hiro-o918/rinkaku";
    license = lib.licenses.mit;
    mainProgram = "rinkaku";
    platforms = lib.platforms.unix;
  };
}
