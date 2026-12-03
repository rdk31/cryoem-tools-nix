{
  lib,
  buildPythonPackage,
  fetchFromGitHub,
  setuptools,
  biopython,
  einops,
  fair-esm,
  loguru,
  matplotlib,
  mrcfile,
  numpy,
  pandas,
  psutil,
  pyhmmer,
  scipy,
  torch,
  tqdm,
}:
buildPythonPackage (finalAttrs: {
  pname = "model-angelo";
  version = "1.0.18";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "3dem";
    repo = "model-angelo";
    tag = "v${finalAttrs.version}";
    hash = "sha256-grw2L6QMKws/8NzHFtocJZH20RNgMnOAE8ypAjE73JY=";
  };

  build-system = [ setuptools ];
  pythonRelaxDeps = [
    "numpy"
    "pyhmmer"
  ];
  dependencies = [
    biopython
    einops
    fair-esm
    loguru
    matplotlib
    mrcfile
    numpy
    pandas
    psutil
    pyhmmer
    scipy
    torch
    tqdm
  ];
  pythonImportsCheck = [
    "model_angelo.apps.build"
    "model_angelo.apps.hmm_search"
  ];

  meta = {
    description = "Automated atomic model building for cryo-EM maps";
    homepage = "https://github.com/3dem/model-angelo";
    license = lib.licenses.mit;
    mainProgram = "model_angelo";
  };
})
