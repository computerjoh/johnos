{
  lib,
  python3Packages,
  fetchFromGitHub,
}:
python3Packages.buildPythonApplication rec {
  pname = "claude-swap";
  version = "1.4.0";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "realiti4";
    repo = "claude-swap";
    tag = "v${version}";
    hash = "sha256-W1cv4j7JS0d6FAFWCO+epPvxU1HLCqqE5/laY527KZM=";
  };

  build-system = [python3Packages.hatchling];

  dependencies = with python3Packages; [
    textual
    truststore
  ];

  nativeCheckInputs = with python3Packages; [
    pytestCheckHook
    pytest-asyncio
    pytest-xdist
  ];

  # The suite's real-store guard treats nixbld's home (/build) as the live
  # account store, so pytest's scratch space has to live outside it.
  preCheck = ''
    export HOME=$(mktemp -d)
    export TMPDIR=/tmp/claude-swap-tests
    mkdir -p $TMPDIR
  '';
  pytestFlags = ["-p" "no:cacheprovider"];
  # Sandbox-only: no process start times, and a path premise that /tmp breaks.
  disabledTests = [
    "test_own_process_started_in_the_past"
    "test_arbitrary_claude_config_dir_is_not_dropped_by_the_hint_prefilter"
  ];

  pythonImportsCheck = ["claude_swap"];

  meta = {
    description = "Switch between multiple Claude Code accounts";
    homepage = "https://github.com/realiti4/claude-swap";
    license = lib.licenses.mit;
    platforms = lib.platforms.linux;
    mainProgram = "cswap";
  };
}
