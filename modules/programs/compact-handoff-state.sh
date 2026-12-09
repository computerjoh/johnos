# SessionStart, matcher "compact": runs after compaction, and its plain stdout
# is added to Claude's context (hooks reference, "SessionStart"; 10,000-character
# cap). Adds what a summary can garble, read from git and GitHub rather than
# remembered: the handoff file, branch, uncommitted files, recent commits and
# open PRs. Anthropic's long-running-agent harness starts each session the same
# way: "read the git logs and progress files to get up to speed."
input=$(cat)
transcript=$(jq -r '.transcript_path // empty' <<<"$input")
session=$(jq -r '.session_id // empty' <<<"$input")
cwd=$(jq -r '.cwd // empty' <<<"$input")
cd "${cwd:-.}" 2>/dev/null || exit 0

echo "After compaction, from git and GitHub (current, not remembered):"
if [ -n "$transcript" ] && [ -n "$session" ]; then
  handoff=$({ find "$(dirname "$transcript")/handoffs" -name "*-${session:0:8}.md" 2>/dev/null || true; } | sort | tail -n 1)
  # The docs don't say whether PostCompact (which writes it) runs first.
  if [ -n "$handoff" ]; then
    echo "- Handoff saved at $handoff"
  else
    echo "- Handoffs are saved in $(dirname "$transcript")/handoffs"
  fi
fi
git rev-parse --is-inside-work-tree >/dev/null 2>&1 || exit 0
echo "- Directory: $PWD"
echo "- Branch: $(git branch --show-current 2>/dev/null)"
changed=$(git status --short 2>/dev/null | head -n 20 | sed 's/^/    /')
if [ -n "$changed" ]; then
  echo "- Uncommitted:"
  echo "$changed"
fi
echo "- Last commits:"
git log --oneline -5 2>/dev/null | sed 's/^/    /'
if git remote get-url origin 2>/dev/null | grep -q github.com; then
  prs=$(timeout 10 gh pr list --author @me --state open --limit 10 \
    --json number,title,headRefName \
    -q '.[] | "    #\(.number) \(.title) (\(.headRefName))"' 2>/dev/null || true)
  [ -n "$prs" ] && { echo "- Your open PRs:"; echo "$prs"; }
fi
exit 0
