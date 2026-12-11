{
  lib,
  fetchFromGitHub,
  git,
  rustPlatform,
}:

rustPlatform.buildRustPackage rec {
  pname = "cccc-moznion";
  version = "1.10.3";

  src = fetchFromGitHub {
    owner = "moznion";
    repo = "cccc";
    tag = "v${version}";
    hash = "sha256-kfsUjkpZi1HXjt9re7BDoIZ/jnw0V+Xz7eNCHbckvVo=";
  };

  cargoHash = "sha256-HJ0sG7IkFoGRidprLnAZOU2mzO/5doVqk3KeHzmLYDc=";

  nativeBuildInputs = [ rustPlatform.bindgenHook ];
  nativeCheckInputs = [ git ];

  meta = {
    description = "Measure cognitive and cyclomatic complexity across multiple languages";
    homepage = "https://github.com/moznion/cccc";
    license = lib.licenses.mit;
    mainProgram = "cccc";
  };
}
