# PostCompact: the hook gets the summary in `compact_summary` (hooks reference,
# "PostCompact input"). Save it as a handoff file next to the project's
# transcripts, so a new session can start from it after /clear.
input=$(cat)
summary=$(jq -r '.compact_summary // empty' <<<"$input")
[ -n "$summary" ] || exit 0
transcript=$(jq -r '.transcript_path // empty' <<<"$input")
session=$(jq -r '.session_id // "session"' <<<"$input")
cwd=$(jq -r '.cwd // empty' <<<"$input")
[ -n "$transcript" ] || exit 0

dir="$(dirname "$transcript")/handoffs"
mkdir -p "$dir"
file="$dir/$(date +%Y-%m-%d-%H%M)-${session:0:8}.md"
branch=$(git -C "${cwd:-.}" branch --show-current 2>/dev/null || true)
{
  printf '<!-- Handoff from session %s, %s, in %s%s -->\n\n' \
    "$session" "$(date '+%Y-%m-%d %H:%M')" "$cwd" "${branch:+ on $branch}"
  printf '%s\n' "$summary"
} >"$file"
