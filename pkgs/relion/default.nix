{
  lib,
  fetchFromGitHub,

  pkgsCuda,
  cudaPackages_12_8,

  cmake,
  mpi,
  ghostscript,
  fftw,
  fftwFloat,
  fltk,
  libxft,
  libx11,
  libtiff,
  libpng,
  pbzip2,
  xz,
  zstd,
}:
let
  cudaPackages = cudaPackages_12_8;
  pythonEnv = pkgsCuda.python3.withPackages (
    ps:
    let
      mrcfile = ps.callPackage ./mrcfile.nix { };
    in
    with ps;
    [
      (callPackage ./class-ranker.nix { })
      (callPackage ./topaz.nix { })
      (callPackage ./blush.nix { inherit mrcfile; })
      (callPackage ./dynamight.nix {
        inherit mrcfile;
        tsnecuda = callPackage ./tsnecuda.nix { inherit (pkgsCuda) faiss; };
      })
      (callPackage ./model-angelo.nix {
        inherit mrcfile;
        fair-esm = callPackage ./fair-esm.nix { };
        pyhmmer = callPackage ./pyhmmer.nix { };
      })

      # required for trace_amyloids.py
      starfile
      mrcfile
      matplotlib
      scikit-image
      (callPackage ./skan.nix { })
      opencv-python-headless
    ]
  );
in
cudaPackages.backendStdenv.mkDerivation (finalAttrs: {
  pname = "relion";
  version = "5.1.0";

  src = fetchFromGitHub {
    owner = "3dem";
    repo = "relion";
    tag = finalAttrs.version;
    hash = "sha256-PxzuvMOIKoBjqgAFThbie/wZG0cvlEQEjUt6054zBuU=";
  };

  postPatch = ''
    substituteInPlace src/CPlot2D.cpp \
      --replace-fail '"gs ' '"${lib.getBin ghostscript}/bin/gs '
    substituteInPlace scripts/python_trace_amyloids.in \
      --replace-fail '@Relion_BINARY_DIR@' '@CMAKE_INSTALL_PREFIX@'
  '';

  nativeBuildInputs = [ cmake ];

  cmakeBuildType = "RelWithDebInfo";
  cmakeFlags = [
    "-DFETCH_WEIGHTS=OFF"
    "-DCUDAToolkit_ROOT=${cudaPackages.cudatoolkit}"
    "-DPYTHON_EXE_PATH=${lib.getBin pythonEnv}/bin/python"
    "-DCMAKE_POLICY_VERSION_MINIMUM=3.5" # https://github.com/NixOS/nixpkgs/issues/445447
  ];

  enableParallelBuilding = true;
  hardeningDisable = [ "format" ];
  dontStrip = true;

  buildInputs = [
    ghostscript

    fltk
    libxft
    libx11

    cudaPackages.cuda_cudart
    cudaPackages.libcufft
    cudaPackages.libcurand

    fftw
    fftw.dev
    fftwFloat
    fftwFloat.dev

    libtiff
    libpng
    pbzip2
    xz
    zstd
  ];

  propagatedBuildInputs = [ mpi ];

  meta = {
    description = "Bayesian refinement and reconstruction of cryo-EM structures";
    homepage = "https://relion.readthedocs.io/";
    changelog = "https://github.com/3dem/relion/releases/tag/${finalAttrs.version}";
    license = lib.licenses.gpl2Plus;
    mainProgram = "relion";
    platforms = [
      "aarch64-linux"
      "x86_64-linux"
    ];
  };
})
