{
  lib,
  buildNpmPackage,
  fetchFromGitHub,
}:

buildNpmPackage rec {
  pname = "mcp-searxng";
  version = "2.15.1";

  src = fetchFromGitHub {
    owner = "ihor-sokoliuk";
    repo = "mcp-searxng";
    rev = "v${version}";
    hash = "sha256-1gQFC2wUkCFdSo5nUkxSE5fNaEnpbeXI66VrQVDSfDs=";
  };

  npmDepsHash = "sha256-IfK2IoGulNrTdv+Atm913aVFPsax3mtLgoWWP6mz6qg=";

  meta = {
    description = "MCP Server for SearXNG";
    homepage = "https://github.com/ihor-sokoliuk/mcp-searxng";
    license = lib.licenses.mit;
    platforms = lib.platforms.all;
    mainProgram = "mcp-searxng";
  };
}
