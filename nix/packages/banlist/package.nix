# Command line tool that validates and renders the banlist rules, lists and lock file
{
  lib,
  python3Packages,
}: let
  root = ../../../tools/banlist;
  # Untracked bytecode would otherwise change the source of `path:` builds
  withoutBytecode = lib.fileset.fileFilter (file: !file.hasExt "pyc");
in
  python3Packages.buildPythonApplication {
    pname = "banlist";
    version = "0.1.0";
    pyproject = true;

    src = lib.fileset.toSource {
      inherit root;
      fileset = lib.fileset.unions [
        (root + "/pyproject.toml")
        (withoutBytecode (root + "/src"))
        (withoutBytecode (root + "/tests"))
      ];
    };

    build-system = [python3Packages.hatchling];

    nativeCheckInputs = [python3Packages.pytestCheckHook];

    meta = {
      description = "Validates and renders the banlist rules, lists and lock file";
      mainProgram = "banlist";
    };
  }
