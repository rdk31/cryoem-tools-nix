{
  lib,
  buildPythonPackage,
  fetchFromGitHub,
  hatchling,
  hatch-vcs,
  biopython,
  magicgui,
  matplotlib,
  mrcfile,
  napari,
  numpy,
  pandas,
  pynndescent,
  pyqt6,
  qtpy,
  scikit-learn,
  scipy,
  starfile,
  tensorboard,
  torch,
  torchvision,
  tqdm,
  tsnecuda,
  typer,
  umap-learn,
}:
buildPythonPackage (finalAttrs: {
  pname = "dynamight";
  version = "0.0.0.dev20250918";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "3dem";
    repo = "DynaMight";
    rev = "358db04d5c2ec2997f3f17060a456293f0b02185";
    hash = "sha256-Kbnhnt4LjonzMtIfGPDdiWBGZgRToGjBWm6ZIWgyAi4=";
  };

  env.SETUPTOOLS_SCM_PRETEND_VERSION = finalAttrs.version;
  postPatch = ''
    substituteInPlace pyproject.toml --replace-fail '"PyQt5"' '"PyQt6"'
    substituteInPlace dynamight/evaluation/visualizer.py \
      --replace-fail 'from PyQt5.QtCore import Qt' 'from qtpy.QtCore import Qt'
    substituteInPlace dynamight/utils/utils_new.py --replace-fail 'TSNE(n_jobs=16)' 'TSNE()'
  '';

  build-system = [
    hatchling
    hatch-vcs
  ];
  dependencies = [
    biopython
    magicgui
    matplotlib
    mrcfile
    napari
    numpy
    pandas
    pyqt6
    qtpy
    scikit-learn
    scipy
    starfile
    tensorboard
    torch
    torchvision
    tqdm
    tsnecuda
    typer
    (umap-learn.override {
      # Backport NixOS/nixpkgs#587109 for the pinned Numba stack.
      pynndescent = pynndescent.overridePythonAttrs (old: {
        meta = old.meta // {
          badPlatforms = lib.remove "aarch64-linux" (old.meta.badPlatforms or [ ]);
        };
      });
    })
  ];
  pythonImportsCheck = [ "dynamight" ];

  meta = {
    description = "Estimate continuous molecular motion from cryo-EM images";
    homepage = "https://github.com/3dem/DynaMight";
    license = lib.licenses.bsd3;
    mainProgram = "dynamight";
  };
})
