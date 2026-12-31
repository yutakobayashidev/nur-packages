{
  lib,
  buildNpmPackage,
  fetchFromGitHub,
}:

buildNpmPackage rec {
  pname = "mcp-searxng";
  version = "2.16.0";

  src = fetchFromGitHub {
    owner = "ihor-sokoliuk";
    repo = "mcp-searxng";
    rev = "v${version}";
    hash = "sha256-Py3cTqXJ97FhW3A8g2ywFwfVCGFKppzOu2pNz9VAICY=";
  };

  npmDepsHash = "sha256-iESuVNoSPGWVZVBD1yXF7DqmRN7mVhOd33900GgLGik=";

  meta = {
    description = "MCP Server for SearXNG";
    homepage = "https://github.com/ihor-sokoliuk/mcp-searxng";
    license = lib.licenses.mit;
    platforms = lib.platforms.all;
    mainProgram = "mcp-searxng";
  };
}
