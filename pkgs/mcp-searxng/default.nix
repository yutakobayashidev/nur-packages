{
  lib,
  buildNpmPackage,
  fetchFromGitHub,
}:

buildNpmPackage rec {
  pname = "mcp-searxng";
  version = "2.13.0";

  src = fetchFromGitHub {
    owner = "ihor-sokoliuk";
    repo = "mcp-searxng";
    rev = "v${version}";
    hash = "sha256-Qqkd/RBenrOWX1qnvvy0PdTkq/vJOHAIniJDXUSXKm4=";
  };

  npmDepsHash = "sha256-Z7p6uEnlvADaLLmOpedujGR01VK1Pw+zqJa7P2891m0=";

  meta = {
    description = "MCP Server for SearXNG";
    homepage = "https://github.com/ihor-sokoliuk/mcp-searxng";
    license = lib.licenses.mit;
    platforms = lib.platforms.all;
    mainProgram = "mcp-searxng";
  };
}
