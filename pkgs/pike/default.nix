{
  lib,
  buildGoModule,
  fetchFromGitHub,
}:
buildGoModule rec {
  pname = "pike";
  version = "1.0.18";

  src = fetchFromGitHub {
    owner = "JamesWoolfenden";
    repo = "pike";
    rev = "v${version}";
    hash = "sha256-xzBp4ePZMvgTNPvqfgmp7RKm5GhVK4s8AKm8UaqX9YA=";
  };

  vendorHash = "sha256-dH6NFYRC3wsLRw7gDc/qH+J58J4BKYDkatRE+Osoah8=";

  proxyVendor = true;

  doCheck = false;

  ldflags = [
    "-s"
    "-w"
  ];

  meta = with lib; {
    description = "Tool for determining the minimum IAM permissions required to run OpenTofu/Terraform infrastructure code";
    homepage = "https://github.com/JamesWoolfenden/pike";
    license = licenses.asl20;
    mainProgram = "pike";
  };
}
