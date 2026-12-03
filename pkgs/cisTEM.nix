{
  stdenv,
  fetchFromGitHub,
  autoreconfHook,
  wxwidgets_3_3,
  libtiff,
  libpng,
  mkl,
}:
stdenv.mkDerivation {
  pname = "cisTEM";
  version = "2.0.0-alpha";

  src = fetchFromGitHub {
    owner = "timothygrant80";
    repo = "cisTEM";
    rev = "455de9a1e84bf96fc572ca94d9657aed25cd7a5d";
    hash = "sha256-bX+EHAFZsOOsYxH9A3cyV78REqYLt3AUJtq91RpAFG8=";
  };

  nativeBuildInputs = [ autoreconfHook ];

  buildInputs = [
    wxwidgets_3_3
    libtiff
    libpng
    mkl
  ];

  env = {
    MKLROOT = "${mkl}";
    # Upstream's constants.h uses uint8_t without including its declaration.
    CXXFLAGS = "-fopenmp-simd -include stdint.h";
  };

  configureFlags = [ "--enable-experimental" ];
  enableParallelBuilding = true;

  meta = {
    description = "Single-particle cryo-EM image processing and 3D reconstruction";
    homepage = "https://cistem.org/";
    license = {
      shortName = "Janelia-1.2";
      fullName = "Janelia Research Campus Software License 1.2";
      free = true;
    };
    mainProgram = "cisTEM";
    platforms = [ "x86_64-linux" ];
  };
}
