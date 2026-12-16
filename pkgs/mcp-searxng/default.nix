{
  lib,
  buildNpmPackage,
  fetchFromGitHub,
}:

buildNpmPackage rec {
  pname = "mcp-searxng";
  version = "2.14.0";

  src = fetchFromGitHub {
    owner = "ihor-sokoliuk";
    repo = "mcp-searxng";
    rev = "v${version}";
    hash = "sha256-8VwnQEr7a2pZUUOBkFFrKimSULYYgzfgc9p+5DL3d30=";
  };

  npmDepsHash = "sha256-ROL1vr/4+duXW1IGOM9/OSlv+gdFIMlaVBhDkwNnuIU=";

  meta = {
    description = "MCP Server for SearXNG";
    homepage = "https://github.com/ihor-sokoliuk/mcp-searxng";
    license = lib.licenses.mit;
    platforms = lib.platforms.all;
    mainProgram = "mcp-searxng";
  };
}
