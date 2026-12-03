input=$(cat)
event=$(jq -r .hook_event_name <<<"$input")
output=$(jq -r '[.error, .tool_response.stdout?, .tool_response.stderr?] | map(strings) | join("\n")' <<<"$input")

mapfile -t missing < <(grep -oE '[A-Za-z0-9._+-]+: command not found' <<<"$output" | sed 's/: command not found$//' | sort -u | head -n 5)

hints=()
for cmd in "${missing[@]}"; do
  mapfile -t found < <(nix-locate --minimal --whole-name --at-root "/bin/$cmd" | sed -E 's/\.(out|bin)$//' | sort -u | head -n 5)
  [ ${#found[@]} -eq 0 ] && continue
  if [ ${#found[@]} -eq 1 ]; then
    hints+=("\`$cmd\` isn't installed. Run it without installing: \`nix shell nixpkgs#${found[0]} -c $cmd ...\`")
  else
    hints+=("\`$cmd\` isn't installed. nixpkgs packages that provide it: ${found[*]}. Run it without installing: \`nix shell nixpkgs#<package> -c $cmd ...\`")
  fi
done

[ ${#hints[@]} -eq 0 ] && exit 0
jq -n --arg event "$event" --arg ctx "$(printf '%s\n' "${hints[@]}")" \
  '{hookSpecificOutput: {hookEventName: $event, additionalContext: $ctx}}'
