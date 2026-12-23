{
  lib,
  buildNpmPackage,
  fetchFromGitHub,
}:

buildNpmPackage rec {
  pname = "mcp-searxng";
  version = "2.15.0";

  src = fetchFromGitHub {
    owner = "ihor-sokoliuk";
    repo = "mcp-searxng";
    rev = "v${version}";
    hash = "sha256-a/niWAkwTPNInnLA+alP2ypxEZhUw2MG72k6GuJZdSY=";
  };

  npmDepsHash = "sha256-FFoBLn0K207EbJnC5+Cr7J0KenAmgOrLMoLsMqSyt5c=";

  meta = {
    description = "MCP Server for SearXNG";
    homepage = "https://github.com/ihor-sokoliuk/mcp-searxng";
    license = lib.licenses.mit;
    platforms = lib.platforms.all;
    mainProgram = "mcp-searxng";
  };
}
