# nixpkgs lags upstream releases; drop this once nixpkgs catches up.
{
  codex,
  fetchFromGitHub,
}:
codex.overrideAttrs (_: rec {
  version = "0.177.4";
  buildCommit = "50c90d2e9294930c2a5ee77eb106498f1e2a096e";
  src = fetchFromGitHub {
    owner = "openai";
    repo = "codex";
    rev = buildCommit;
    hash = "sha256-KPYgvk+sJ68urq3E+J/HlvAhv18s21kSCJ0f+z62ABA=";
  };
  cargoHash = "sha256-VhI0Y14sF+WoMW8TF6tJe1/Km1qcJ0P582tU1Z3zsqs=";
})
