{
  lib,
  buildNpmPackage,
  fetchFromGitHub,
  pi-coding-agent,
}:

buildNpmPackage rec {
  pname = "pi-acp";
  version = "0.0.36";

  src = fetchFromGitHub {
    owner = "svkozak";
    repo = "pi-acp";
    rev = "v${version}";
    hash = "sha256-a/96CITPWY0EablzibxhbD3H4QYusWFBbo1nSz0YZKs=";
  };

  npmDepsHash = "sha256-15pACGGJYxTnlfsfsWmKh7gNx5wHyNSWYNXRIfruthw=";

  meta = {
    description = "ACP adapter for pi coding agent";
    homepage = "https://github.com/svkozak/pi-acp";
    license = lib.licenses.mit;
    inherit (pi-coding-agent.meta) platforms;
    mainProgram = "pi-acp";
  };
}
