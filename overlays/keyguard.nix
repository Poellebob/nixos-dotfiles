final: _prev: {
  keyguard = with final; let
    tag = "r20261204";
    homepage = "https://github.com/AChep/keyguard-app";
  in stdenv.mkDerivation (finalAttrs: {
    pname = "keyguard";
    version = "3.12.0";
    src = fetchurl {
      url = "${homepage}/releases/download/${tag}/Keyguard-${finalAttrs.version}-linux-${stdenv.hostPlatform.parsed.cpu.name}.tar.gz";
      hash = {
        x86_64-linux = "sha256-+hlAwNyCc7gonc6wyp9afvYwWQ1nS+8qUMTMfuZ9OgA=";
        aarch64-linux = "sha256-YQgCP3LIR5GK9qGS42EG5p8xoWrRMQvh+K07LCSfBOQ=";
      }.${stdenv.hostPlatform.system};
    };

    nativeBuildInputs = [ autoPatchelfHook makeWrapper ];
    buildInputs = [
      alsa-lib
      cups
      fontconfig
      freetype
      glib
      gtk3
      lcms2
      libglvnd
      libx11
      libxext
      libxi
      libxinerama
      libxrandr
      libxrender
      libxtst
      stdenv.cc.cc.lib
      udev
      zlib
    ];

    dontBuild = true;
    dontStrip = true;
    installPhase = ''
      runHook preInstall
      appDir="$out/libexec/keyguard"
      mkdir -p "$appDir"
      cp -a bin lib "$appDir/"
      cp -a share "$out/"

      test -x "$appDir/lib/app/resources/keyguard-browser-host"
      # Avoid the Wayland approval-window freeze (AChep/keyguard-app#1724).
      substituteInPlace "$appDir/lib/app/Keyguard.cfg" \
        --replace-fail '[JavaOptions]' $'[JavaOptions]\njava-options=-Dskiko.renderApi=SOFTWARE'

      # The jpackage launcher derives the config filename from its executable name.
      makeWrapper "$appDir/bin/Keyguard" "$out/bin/Keyguard" \
        --prefix LD_LIBRARY_PATH : ${lib.makeLibraryPath finalAttrs.buildInputs}
      runHook postInstall
    '';

    meta = {
      description = "Third-party client for the Bitwarden platform and KeePass databases";
      inherit homepage;
      changelog = "${homepage}/releases/tag/${tag}";
      mainProgram = "Keyguard";
      license = lib.licenses.unfree;
      platforms = [ "x86_64-linux" "aarch64-linux" ];
    };
  });
}
