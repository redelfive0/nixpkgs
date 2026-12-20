{
  lib,
  stdenv,
  appimageTools,
  fetchurl,
}:

let
  pname = "sidra";
  version = "1.3.4";
  sources = {
    x86_64-linux = {
      arch = "x86_64";
      hash = "sha256-sC1p+GmuBtpLw+qNFihfVAgMNzpr4oNMC7OS74HCigk=";
    };
    aarch64-linux = {
      arch = "arm64";
      hash = "sha256-k+Mc88ufywP1EwL5iwoWIjoPHv2sKH/tin52ToSznQw=";
    };
  };
  source = sources.${stdenv.hostPlatform.system};
  src = fetchurl {
    url = "https://github.com/wimpysworld/sidra/releases/download/${version}/Sidra-linux-${source.arch}.AppImage";
    inherit (source) hash;
  };
in
appimageTools.wrapType2 (finalAttrs: {
  inherit pname version src;

  extraInstallCommands = ''
    mkdir -p $out/share/icons
    cp -r ${finalAttrs.contents}/usr/share/icons/hicolor $out/share/icons
    install -m 444 -D ${finalAttrs.contents}/sidra.desktop -t $out/share/applications
    substituteInPlace $out/share/applications/sidra.desktop \
      --replace-fail 'Exec=AppRun %U' 'Exec=sidra %U'
  '';

  meta = {
    description = "Elegant Apple Music desktop client";
    homepage = "https://sidra.wimpys.world/";
    license = lib.licenses.blueOak100;
    maintainers = with lib.maintainers; [ redearth ];
    platforms = [
      "x86_64-linux"
      "aarch64-linux"
    ];
    sourceProvenance = with lib.sourceTypes; [ binaryNativeCode ];
    mainProgram = "sidra";
  };
})
