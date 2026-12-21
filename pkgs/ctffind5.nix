{
  lib,
  stdenvNoCC,
  fetchurl,
  autoPatchelfHook,
  libz,
}:
stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "ctffind5";
  version = "5.0.2";

  src = fetchurl {
    url = "https://grigoriefflab.umassmed.edu/system/tdf/ctffind-${finalAttrs.version}.tar.gz?file=1&type=page&id=26";
    hash = "sha256-x7ZWRtZmtGruNf1J0oMAXmTczY0fHf5hQF9NoQ0i76I=";
  };

  # The binary archive omits COPYING. Use the revision reported by ctffind.
  licenseFile = fetchurl {
    url = "https://raw.githubusercontent.com/timothygrant80/cisTEM/b21db55a91366fe4f75301c56091d213bbd326eb/COPYING";
    hash = "sha256-I3kkVQKjecsi7aCNJqweCYsLpGjIG4S7J58yuu03nFI=";
  };

  nativeBuildInputs = [ autoPatchelfHook ];
  buildInputs = [ libz ];

  installPhase = ''
    runHook preInstall
    install -Dm755 bin/ctffind "$out/bin/ctffind5"
    install -Dm755 -t "$out/bin" bin/applyctf
    install -Dm644 "$licenseFile" "$out/share/doc/ctffind5/COPYING"
    runHook postInstall
  '';

  meta = {
    description = "Estimate contrast transfer function parameters, sample tilt and thickness from electron micrographs";
    homepage = "https://grigoriefflab.umassmed.edu/ctf_estimation_ctffind_ctftilt";
    license = {
      shortName = "Janelia-1.2";
      fullName = "Janelia Research Campus Software License 1.2";
      free = true;
    };
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    mainProgram = "ctffind5";
    platforms = [ "x86_64-linux" ];
  };
})
