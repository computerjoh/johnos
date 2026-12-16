final: prev: {
  claude-desktop = final.callPackage ./claude-desktop {};
  claude-swap = final.callPackage ./claude-swap {};
  codex = final.callPackage ./codex {inherit (prev) codex;};
}
