{
  lib,
  buildPythonPackage,
  fetchPypi,
  cmake,
  cython,
  ninja,
  psutil,
  scikit-build-core,
}:
buildPythonPackage (finalAttrs: {
  pname = "pyhmmer";
  version = "0.11.4";
  pyproject = true;

  src = fetchPypi {
    inherit (finalAttrs) pname version;
    hash = "sha256-3Bu4VD01DYowwhsKbsn286nzp4qMyuqh0wA7iIAQCe8=";
  };

  nativeBuildInputs = [
    cmake
    ninja
  ];
  dontUseCmakeConfigure = true;
  build-system = [
    cython
    scikit-build-core
  ];
  dependencies = [ psutil ];
  pythonImportsCheck = [ "pyhmmer.hmmer" ];

  meta = {
    description = "Python interface to HMMER";
    homepage = "https://pyhmmer.readthedocs.io/";
    license = lib.licenses.mit;
  };
})
