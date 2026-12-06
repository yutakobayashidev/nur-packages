{
  lib,
  buildGo126Module,
  fetchFromGitHub,
}:
buildGo126Module rec {
  pname = "bumblebee";
  version = "0.2.0";

  src = fetchFromGitHub {
    owner = "perplexityai";
    repo = "bumblebee";
    rev = "v${version}";
    hash = "sha256-wX4Jy9fbYCBzpMK3hv7yD6ZcpGxt9qHV2/W6ziTVzKY=";
  };

  vendorHash = null;

  subPackages = [ "cmd/bumblebee" ];

  ldflags = [
    "-s"
    "-w"
    "-X main.Version=v${version}"
  ];

  meta = with lib; {
    description = "Read-only inventory collector for package, extension, and developer-tool metadata";
    homepage = "https://github.com/perplexityai/bumblebee";
    license = licenses.asl20;
    mainProgram = "bumblebee";
  };
}
