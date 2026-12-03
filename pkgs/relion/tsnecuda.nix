{
  lib,
  buildPythonPackage,
  fetchFromGitHub,
  cmake,
  cudaPackages,
  faiss,
  lapack,
  blas,
  numpy,
  setuptools,
}:
(buildPythonPackage.override { stdenv = cudaPackages.backendStdenv; }) (finalAttrs: {
  pname = "tsnecuda";
  version = "4.2.1";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "CannyLab";
    repo = "tsne-cuda";
    tag = finalAttrs.version;
    hash = "sha256-PgQFKPPbil3r9+73djhqzcjY0LvWAd/jX7B30V2PGyc=";
  };

  nativeBuildInputs = [
    cmake
    cudaPackages.cuda_nvcc
  ];
  buildInputs = [
    blas
    faiss
    lapack
    cudaPackages.cccl
    cudaPackages.cuda_cudart
    cudaPackages.libcublas
    cudaPackages.libcufft
    cudaPackages.libcurand
  ];
  build-system = [ setuptools ];
  dependencies = [ numpy ];

  dontUseCmakeConfigure = true;
  preBuild = ''
    cmake -S . -B build -DTSNECUDA_PIP_WHEEL=ON \
      -DCMAKE_CUDA_ARCHITECTURES="${cudaPackages.flags.cmakeCudaArchitecturesString}"
    cmake --build build --parallel "$NIX_BUILD_CORES" --target write_version_string_to_python
    cd build/python
  '';
  pythonImportsCheck = [ "tsnecuda" ];

  meta = {
    description = "GPU-accelerated t-SNE dimensionality reduction";
    homepage = "https://github.com/CannyLab/tsne-cuda";
    license = lib.licenses.bsd3;
  };
})
