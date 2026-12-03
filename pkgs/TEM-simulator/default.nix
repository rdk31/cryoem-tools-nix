{
  lib,
  stdenv,
  fetchzip,
  fftw,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "TEM-simulator";
  version = "1.3";

  src = fetchzip {
    url = "mirror://sourceforge/tem-simulator/TEM-simulator_${finalAttrs.version}.zip";
    hash = "sha256-QuZCudYX2hoOsYxyvPvWBzF/fUr60+1zCA1XiIiQwUM=";
  };

  patches = [ ./va-list.patch ];

  buildInputs = [ fftw ];

  makeFlags = [
    "-C"
    "src"
    "CC=${stdenv.cc.targetPrefix}cc"
  ];
  enableParallelBuilding = true;

  installPhase = ''
    runHook preInstall
    install -Dm755 src/TEM-simulator "$out/bin/TEM-simulator"
    runHook postInstall
  '';

  meta = {
    description = "Simulate transmission electron microscope images and tilt series of biological samples";
    homepage = "https://tem-simulator.sourceforge.net/";
    license = lib.licenses.gpl3Plus;
    platforms = lib.platforms.linux;
    mainProgram = "TEM-simulator";
  };
})
