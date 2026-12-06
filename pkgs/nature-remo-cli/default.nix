{
  lib,
  buildGoModule,
  fetchFromGitHub,
}:

buildGoModule rec {
  pname = "nature-remo-cli";
  version = "0.3.2";

  src = fetchFromGitHub {
    owner = "chroju";
    repo = "nature-remo-cli";
    rev = "v${version}";
    hash = "sha256-pl7eoTsxzvOMiKjgUJFngPh1wvVxxvQMkJRZz6CSZFI=";
  };

  vendorHash = "sha256-4xmvVr//yy74VZ5IvHfL2WkZL6+CPPDD5/mfOuSInV0=";

  env.CGO_ENABLED = 0;

  postPatch = ''
    substituteInPlace main.go \
      --replace-fail 'version = "0.3.0"' 'version = "${version}"'
  '';

  postInstall = ''
    mv $out/bin/nature-remo-cli $out/bin/remo
  '';

  meta = {
    description = "Unofficial command line interface for Nature Remo";
    homepage = "https://github.com/chroju/nature-remo-cli";
    license = lib.licenses.mit;
    mainProgram = "remo";
  };
}
