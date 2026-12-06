{
  lib,
  buildGoModule,
  fetchFromGitHub,
  installShellFiles,
}:
buildGoModule rec {
  pname = "roots";
  version = "0.4.2";

  src = fetchFromGitHub {
    owner = "k1LoW";
    repo = "roots";
    rev = "v${version}";
    hash = "sha256-neK1K3Emam70LJR/oVi1Gn0dNM+OC6X5TyAufQJE7BQ=";
  };

  vendorHash = "sha256-po/kY9zXId2qvk3oNgdrgFLEbVIWedYjfqMfdX4J5Ls=";

  ldflags = [
    "-s"
    "-w"
    "-X github.com/k1LoW/roots/version.Version=${version}"
  ];

  nativeBuildInputs = [ installShellFiles ];

  postInstall = ''
    $out/bin/roots completion bash > roots.bash
    $out/bin/roots completion fish > roots.fish
    $out/bin/roots completion zsh > _roots

    installShellCompletion --cmd roots \
      --bash roots.bash \
      --fish roots.fish \
      --zsh _roots
  '';

  meta = with lib; {
    description = "CLI for finding root directories in monorepo";
    homepage = "https://github.com/k1LoW/roots";
    license = licenses.mit;
    mainProgram = "roots";
  };
}
