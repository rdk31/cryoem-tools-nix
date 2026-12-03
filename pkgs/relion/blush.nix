{
  lib,
  buildPythonPackage,
  fetchFromGitHub,
  setuptools,
  filelock,
  loguru,
  mrcfile,
  numpy,
  torch,
  torchvision,
}:
buildPythonPackage {
  pname = "relion-blush";
  version = "0.0.1";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "3dem";
    repo = "relion-blush";
    rev = "ab48e6380e66b9aaf52362e86e060e9b9d8a40fd";
    hash = "sha256-ITR9evqhMcZk/2d7BzYSUctXQFcT2FOO8S9Mu9sfjIY=";
  };

  postPatch = ''
    substituteInPlace relion_blush/util.py \
      --replace-fail '                os.makedirs(dest_dir, exist_ok=True)' \
                     '            os.makedirs(dest_dir, exist_ok=True)'
  '';

  build-system = [ setuptools ];
  dependencies = [
    filelock
    loguru
    mrcfile
    numpy
    torch
    torchvision
  ];
  pythonImportsCheck = [ "relion_blush" ];

  meta = {
    description = "Denoising regularisation for RELION refinement";
    homepage = "https://github.com/3dem/relion-blush";
    license = lib.licenses.mit;
  };
}
