{
  lib,
  buildGo126Module,
  fetchFromGitHub,
}:
buildGo126Module rec {
  pname = "bumblebee";
  version = "0.2.1";

  src = fetchFromGitHub {
    owner = "perplexityai";
    repo = "bumblebee";
    rev = "v${version}";
    hash = "sha256-vhOSGkdaykNIMfR8ZPGoFmUY8vaKOr+m6QPurcpf2Uk=";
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
