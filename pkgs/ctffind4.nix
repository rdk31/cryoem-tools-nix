{
  lib,
  stdenv,
  fetchzip,
  makeWrapper,
  wxwidgets_3_3,
  fftwFloat,
  libz,
  libtiff,
  libjpeg,
  mklSupport ? stdenv.hostPlatform.isx86_64,
  mkl,
  bc,
  coreutils,
  gawk,
  gnugrep,
  gnuplot,
  gnused,
}:
stdenv.mkDerivation (finalAttrs: {
  pname = "ctffind4";
  version = "4.1.14";

  src = fetchzip {
    url = "https://grigoriefflab.umassmed.edu/system/tdf/ctffind-${finalAttrs.version}.tar.gz?file=1&id=26&type=page";
    hash = "sha256-LroMxHO+bEHqrE3hTOJwcma1D7jGlOH3vOcNRug8EKg=";
  };

  postPatch = lib.optionalString (!stdenv.hostPlatform.isx86_64) ''
    substituteInPlace src/core/matrix.cpp \
      --replace-fail \
        '#define _AL_SINCOS(x, s, c)  __asm__ ("fsincos" : "=t" (c), "=u" (s) : "0" (x))' \
        '#define _AL_SINCOS(x, s, c) do { (s) = sin(x); (c) = cos(x); } while (0)'
  '';

  nativeBuildInputs = [ makeWrapper ];

  buildInputs = [
    wxwidgets_3_3
    fftwFloat
    libz
    libtiff
    libjpeg
  ]
  ++ lib.optional mklSupport mkl;

  configureFlags = [ "--enable-openmp" ] ++ lib.optional (!mklSupport) "--disable-mkl";
  enableParallelBuilding = true;

  postInstall = ''
    mv "$out/bin/ctffind" "$out/bin/ctffind4"
    mv "$out/bin/ctffind_plot_results.sh" "$out/bin/ctffind4_plot_results.sh"
  '';

  postFixup = ''
    wrapProgram "$out/bin/ctffind4_plot_results.sh" \
      --prefix PATH : ${
        lib.makeBinPath [
          bc
          coreutils
          gawk
          gnugrep
          gnuplot
          gnused
        ]
      }
  '';

  meta = {
    description = "Estimate contrast transfer function parameters from electron micrographs";
    homepage = "https://grigoriefflab.umassmed.edu/ctffind4";
    license = {
      shortName = "Janelia-1.2";
      fullName = "Janelia Research Campus Software License 1.2";
      free = true;
    };
    mainProgram = "ctffind4";
    platforms = [
      "aarch64-linux"
      "x86_64-linux"
    ];
  };
})
