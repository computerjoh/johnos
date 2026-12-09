# PreCompact: Claude Code uses this hook's stdout as instructions for the
# compaction summary (hooks reference, "PreCompact output"; 10,000-character cap).
# Asks for the summary to end in the handoff shape John pastes into new
# sessions, keeping recall first (Anthropic, "Effective context engineering for
# AI agents": "start by maximizing recall").
input=$(cat)
custom=$(jq -r '.custom_instructions // empty' <<<"$input")

cat <<'TEXT'
Write the summary so a fresh session could continue from it alone. Favor
recall over brevity: keep exact PR and issue numbers, branch names, worktree
paths, file paths, commands and error messages.

End it with a section titled "Handoff", in this shape:

1. The task in one line, then the plan doc, issue or memory file to read
   first, if there is one.
2. State (with today's date): PRs merged and PRs open, each with its number,
   what it does and who merges it; the branch and worktree; what is verified
   (tests, CI, screenshots, a demo John saw) and what couldn't be verified,
   with why.
3. Decided by John: each decision in his own words, with what he rejected or
   said not to do. Don't paraphrase these away.
4. Waiting on John: questions asked and not answered yet. Nothing that
   depends on them happens before he answers.
5. Next, in order: numbered steps.
TEXT

if [ -n "$custom" ]; then
  printf '\nJohn also asked for this compaction: %s\n' "$custom"
fi
