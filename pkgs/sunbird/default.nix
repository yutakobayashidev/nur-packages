{
  lib,
  stdenvNoCC,
  fetchurl,
  brotli,
  gnutar,
  makeDesktopItem,
  noto-fonts-cjk-sans-static,
  steam-run,
}:

let
  pname = "sunbird";
  version = "0.8.0";
  discordVersion = "2.0.100825";

  discordDistro = fetchurl {
    url = "https://development.dl2.discordapp.net/distro/phoenix/development/linux/x64/${discordVersion}/full.distro";
    hash = "sha256-DXwvix5nLvluDtKT46Urf/IEvJfuE2pXh/3+V73aVAI=";
  };

  loader = fetchurl {
    url = "https://github.com/sunbird-tools/sunbird/releases/download/v${version}/libphoenix-linux-x86_64.so";
    hash = "sha256-oATc3veZGv+tT30+uqU2FXZuZ3Tm5eCVXvt7J48EuLA=";
  };

  desktopItem = makeDesktopItem {
    name = "com.discord.libdiscord";
    desktopName = "Sunbird";
    comment = "Discord with Sunbird";
    exec = "sunbird %U";
    icon = "com.discord.libdiscord";
    startupWMClass = "com.discord.libdiscord";
    categories = [
      "Network"
      "InstantMessaging"
    ];
    mimeTypes = [ "x-scheme-handler/discord" ];
  };

  gateOnlyDesktopItem = makeDesktopItem {
    name = "sunbird-gate-only";
    desktopName = "Sunbird (access gate only)";
    comment = "Discord past the access gate, without plugins";
    exec = "sunbird --no-runtime %U";
    icon = "com.discord.libdiscord";
    categories = [
      "Network"
      "InstantMessaging"
    ];
  };
in
stdenvNoCC.mkDerivation {
  inherit pname version;

  dontUnpack = true;
  dontBuild = true;
  dontFixup = true;

  nativeBuildInputs = [
    brotli
    gnutar
  ];

  installPhase = ''
    runHook preInstall

    mkdir -p "$out/bin" "$out/lib/sunbird" "$out/opt/discord-phoenix" "$out/share/sunbird"

    brotli -dc < ${discordDistro} | tar -x -C "$out/opt/discord-phoenix" --strip-components=1 files
    echo "${discordVersion}" > "$out/opt/discord-phoenix/.install-discord"

    cp ${loader} "$out/lib/sunbird/libphoenix.so"

    # GPUI renders the variable NotoSansCJK-VF at its thinnest master, so
    # put the static fonts first and reject the variable ones.
    cat > "$out/share/sunbird/fonts.conf" <<EOF
    <?xml version="1.0"?>
    <!DOCTYPE fontconfig SYSTEM "urn:fontconfig:fonts.dtd">
    <fontconfig>
      <include ignore_missing="yes">/etc/fonts/fonts.conf</include>
      <dir>${noto-fonts-cjk-sans-static}/share/fonts</dir>
      <selectfont>
        <rejectfont>
          <glob>*NotoSansCJK-VF*</glob>
          <glob>*NotoSansMonoCJK-VF*</glob>
        </rejectfont>
      </selectfont>
    </fontconfig>
    EOF

    cat > "$out/bin/sunbird" <<EOF
    #!/bin/sh
    set -eu
    if [ -z "\''${XDG_RUNTIME_DIR:-}" ] && [ -d "/run/user/\$(id -u)" ]; then
      export XDG_RUNTIME_DIR="/run/user/\$(id -u)"
    fi
    if [ -z "\''${WAYLAND_DISPLAY:-}" ] && [ -n "\''${XDG_RUNTIME_DIR:-}" ]; then
      for sock in "\$XDG_RUNTIME_DIR"/wayland-[0-9]*; do
        [ -S "\$sock" ] || continue
        export WAYLAND_DISPLAY="\''${sock##*/}"
        break
      done
    fi
    while [ "\''${1:-}" = "--no-runtime" ] || [ "\''${1:-}" = "--gate-only" ]; do
      export SUNBIRD_GATE_ONLY=1
      shift
    done
    export FONTCONFIG_FILE="$out/share/sunbird/fonts.conf"
    export LD_PRELOAD="$out/lib/sunbird/libphoenix.so\''${LD_PRELOAD:+:\$LD_PRELOAD}"
    exec ${lib.getExe steam-run} "$out/opt/discord-phoenix/bin/discord-phoenix" "\$@"
    EOF
    chmod +x "$out/bin/sunbird"

    install -Dm644 -t "$out/share/applications" \
      ${desktopItem}/share/applications/com.discord.libdiscord.desktop \
      ${gateOnlyDesktopItem}/share/applications/sunbird-gate-only.desktop

    runHook postInstall
  '';

  meta = {
    description = "Discord Phoenix with the Sunbird client modification and plugin platform";
    homepage = "https://github.com/sunbird-tools/sunbird";
    # The loader is EUPL-1.2; the bundled Discord Phoenix client is proprietary.
    license = with lib.licenses; [
      eupl12
      unfree
    ];
    sourceProvenance = with lib.sourceTypes; [ binaryNativeCode ];
    platforms = [ "x86_64-linux" ];
    mainProgram = "sunbird";
  };
}
