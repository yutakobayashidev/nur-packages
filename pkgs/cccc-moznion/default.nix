{
  lib,
  fetchFromGitHub,
  git,
  rustPlatform,
}:

rustPlatform.buildRustPackage rec {
  pname = "cccc-moznion";
  version = "1.10.2";

  src = fetchFromGitHub {
    owner = "moznion";
    repo = "cccc";
    tag = "v${version}";
    hash = "sha256-VZo4JfcvfN06j//zNx3a1+iDPFdShOJ2KBTFnNaL5dY=";
  };

  cargoHash = "sha256-bwuUICL6t5J1ZkTZKdKKKACWhCXVCvjbara28NtkLek=";

  nativeBuildInputs = [ rustPlatform.bindgenHook ];
  nativeCheckInputs = [ git ];

  meta = {
    description = "Measure cognitive and cyclomatic complexity across multiple languages";
    homepage = "https://github.com/moznion/cccc";
    license = lib.licenses.mit;
    mainProgram = "cccc";
  };
}
