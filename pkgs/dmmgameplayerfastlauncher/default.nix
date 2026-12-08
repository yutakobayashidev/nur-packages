{
  lib,
  stdenvNoCC,
  python313,
  callPackage,
  makeWrapper,
  makeDesktopItem,
  copyDesktopItems,
  chromedriver,
  geckodriver,
}:

let
  # Linux support is only on master; the latest tag (v6.4.0) is Windows-only.
  rev = "fe42d3d059c84d1b52d4ef20dca6bc0e6d58f948";

  src = builtins.fetchTarball {
    url = "https://github.com/fa0311/DMMGamePlayerFastLauncher/archive/${rev}.tar.gz";
    sha256 = "1v11y7n7ilgm80lbgf4556pxmdqz3jdhralgrk5g471phgqqr1nh";
  };

  pyproject-nix-src = builtins.fetchTarball {
    url = "https://github.com/pyproject-nix/pyproject.nix/archive/d43f0e74444c1f266c640fc49ce6ce6fb69d33c3.tar.gz";
    sha256 = "1d5qx0skdpwzrpg8hjfc11spwjjw9j8gd36mhw0gsbysgdp1lhrm";
  };

  uv2nix-src = builtins.fetchTarball {
    url = "https://github.com/pyproject-nix/uv2nix/archive/c361746c7d630d98b972378290547c8d35542a7a.tar.gz";
    sha256 = "08xh8gsz4r6pxri2px657399r9w6wiq92mal8r3qkb999h43a8fw";
  };

  pyproject-build-systems-src = builtins.fetchTarball {
    url = "https://github.com/pyproject-nix/build-system-pkgs/archive/bdbc5f8dd2ad6136bb2ccecb14f6ec343965b194.tar.gz";
    sha256 = "1n4rq6pszzhs6jc9lcgrc2i4sqzr76i110nz6qln047d1r78a4nc";
  };

  pyproject-nix-lib = import pyproject-nix-src {
    inherit lib;
  };

  uv2nix-module = import uv2nix-src {
    inherit lib;
    pyproject-nix = pyproject-nix-lib;
  };

  build-systems-overlays = import pyproject-build-systems-src {
    inherit lib;
    uv2nix = uv2nix-module;
    pyproject-nix = pyproject-nix-lib;
  };

  workspace = uv2nix-module.lib.workspace.loadWorkspace {
    workspaceRoot = src;
  };

  overlay = workspace.mkPyprojectOverlay {
    sourcePreference = "wheel";
  };

  pythonSet =
    (callPackage pyproject-nix-lib.build.packages {
      python = python313;
    }).overrideScope
      (
        lib.composeManyExtensions [
          build-systems-overlays.default
          overlay
        ]
      );

  # The runtime and the settings window; the build and dev groups are for
  # PyInstaller and linting only.
  venv = pythonSet.mkVirtualEnv "dmmgameplayerfastlauncher-env" {
    dmmgameplayerfastlauncher = [ "gui" ];
  };

  # nixpkgs builds the _tkinter extension as a separate package.
  tkinterPath = "${python313.pkgs.tkinter}/${python313.sitePackages}";
in
stdenvNoCC.mkDerivation {
  pname = "dmmgameplayerfastlauncher";
  version = "6.5.0-unstable-2026-12-06";

  inherit src;

  nativeBuildInputs = [
    makeWrapper
    copyDesktopItems
  ];

  # The v5.5.2 migration deletes stale translations from assets/, which is in
  # the read-only store here and no longer ships those files.
  postPatch = ''
    substituteInPlace DMMGamePlayerFastLauncher/static/loder.py \
      --replace-fail 'Path(AssetsPathConfig.I18N).joinpath("app.ja.yml").unlink(missing_ok=True)' pass \
      --replace-fail 'Path(AssetsPathConfig.I18N).joinpath("app.en.yml").unlink(missing_ok=True)' pass
  '';

  dontBuild = true;

  installPhase = ''
    runHook preInstall

    share=$out/share/dmmgameplayerfastlauncher
    mkdir -p $share $out/bin
    cp -r DMMGamePlayerFastLauncher assets $share/
    # The help tab reads this file; upstream generates it before running.
    ${venv}/bin/python tools/licenses.py LICENSE $share/assets/license/LICENSE

    install -Dm644 assets/icons/DMMGamePlayerFastLauncher.png \
      $out/share/icons/hicolor/256x256/apps/dmmgameplayerfastlauncher.png

    # data/ and assets/ are resolved relative to the working directory, so run
    # from a writable state directory that links the read-only assets.
    makeWrapper ${venv}/bin/python $out/bin/dmmgameplayerfastlauncher \
      --prefix PYTHONPATH : ${tkinterPath} \
      --prefix PATH : ${
        lib.makeBinPath [
          chromedriver
          geckodriver
        ]
      } \
      --run 'state="''${XDG_DATA_HOME:-$HOME/.local/share}/DMMGamePlayerFastLauncher"' \
      --run 'mkdir -p "$state"' \
      --run 'ln -sfn '"$share"'/assets "$state/assets"' \
      --run 'cd "$state"' \
      --add-flags $share/DMMGamePlayerFastLauncher/DMMGamePlayerFastLauncher.py

    runHook postInstall
  '';

  desktopItems = [
    (makeDesktopItem {
      name = "dmmgameplayerfastlauncher";
      desktopName = "DMMGamePlayerFastLauncher";
      exec = "dmmgameplayerfastlauncher";
      icon = "dmmgameplayerfastlauncher";
      categories = [ "Game" ];
    })
  ];

  passthru = {
    inherit venv;
  };

  meta = {
    description = "Launcher that starts DMM GAMES titles without DMM GAME PLAYER";
    homepage = "https://github.com/fa0311/DMMGamePlayerFastLauncher";
    license = lib.licenses.mit;
    mainProgram = "dmmgameplayerfastlauncher";
    platforms = lib.platforms.linux;
  };
}
