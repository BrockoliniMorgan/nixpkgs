{
  lib,
  buildPythonPackage,
  fetchFromGitHub,
  hatch-vcs,
  hatchling,
  hatch-fancy-pypi-readme,
  python-sbom,
  pytest-asyncio,
  pytest-mock,
  pytest-timeout,
  pytestCheckHook,
  stdenv,
}:

buildPythonPackage (finalAttrs: {
  pname = "filelock";
  version = "4.3.2";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "tox-dev";
    repo = "filelock";
    tag = finalAttrs.version;
    hash = "sha256-rjncnoazYe7+6SncqhDoS9vcoZnpENyu4230AXqk3UI=";
  };

  build-system = [
    hatch-vcs
    hatchling
    hatch-fancy-pypi-readme
    (python-sbom.overridePythonAttrs { doCheck = false; })
  ]
  # Currently this is only hatchling, but in case it changes in the future:
  ++ python-sbom.passthru.optional-dependencies.hatch;

  nativeCheckInputs = [
    pytest-asyncio
    pytest-mock
    pytest-timeout
    pytestCheckHook
  ];

  pythonImportsCheck = [ "filelock" ];

  disabledTestPaths = [
    # Circular dependency with virtualenv
    "tests/test_installed_package.py"
    # Very prone to timeouts on busy machines
    # "tests/test_filelock.py"
    # "tests/test_read_write.py"
  ];

  doCheck = !stdenv.hostPlatform.isFreeBSD;

  meta = {
    changelog = "https://github.com/tox-dev/filelock/blob/${finalAttrs.src.tag}/docs/changelog.rst";
    description = "Platform independent file lock for Python";
    homepage = "https://github.com/benediktschmitt/py-filelock";
    license = lib.licenses.mit;
    maintainers = [ ];
  };
})
