{
  lib,
  buildGoModule,
  fetchFromGitHub,
}:
buildGoModule rec {
  pname = "tfmv";
  version = "1.0.1-0";

  src = fetchFromGitHub {
    owner = "suzuki-shunsuke";
    repo = "tfmv";
    rev = "v${version}";
    hash = "sha256-efBoS4CmSmj4P4C4s4rBINlnbiz+xVsaA+IGo1c6DLs=";
  };

  vendorHash = "sha256-oniyzqA1fpzd2fG/UA7GP7BautmfVo6oqpc90VfeihU=";

  subPackages = [ "cmd/tfmv" ];

  ldflags = [
    "-s"
    "-w"
    "-X main.version=${version}"
  ];

  meta = with lib; {
    description = "CLI to rename Terraform resources, data sources, and modules and generate moved blocks";
    homepage = "https://github.com/suzuki-shunsuke/tfmv";
    license = licenses.mit;
    mainProgram = "tfmv";
    platforms = platforms.unix;
  };
}
