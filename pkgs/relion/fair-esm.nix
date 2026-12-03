{
  lib,
  buildPythonPackage,
  fetchFromGitHub,
  setuptools,
  torch,
}:
buildPythonPackage (finalAttrs: {
  pname = "fair-esm";
  version = "1.0.3";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "facebookresearch";
    repo = "esm";
    tag = "v${finalAttrs.version}";
    hash = "sha256-vtoQsSkJQFxtHpOb1wZJ35Exj8LcKrYOfV1vx37sOKM=";
  };

  build-system = [ setuptools ];
  dependencies = [ torch ];
  pythonImportsCheck = [ "esm" ];

  meta = {
    description = "Evolutionary scale modeling of protein sequences";
    homepage = "https://github.com/facebookresearch/esm";
    license = lib.licenses.mit;
  };
})
