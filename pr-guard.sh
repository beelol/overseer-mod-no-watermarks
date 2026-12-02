# No watermarks: Claude Code's PreToolUse hook for Bash commands.
#
# Refuses `gh pr create` and `gh pr edit` whose title or body (inline or a --body-file) carries
# tool attribution, and `git commit` or `git push` with --no-verify, which would skip the commit
# and branch checks. Claude Code passes the tool call as JSON on stdin; exit 2 refuses it and
# shows the reason to the agent. It reads nothing else and writes nothing.

input=$(cat)
command=$(printf '%s' "$input" | /usr/bin/sed -En 's/.*"command"[[:space:]]*:[[:space:]]*"(([^"\\]|\\.)*)".*/\1/p' | /usr/bin/head -c 200000)
[ -n "$command" ] || exit 0

attribution='(co-authored-by:[^\\]*(claude|anthropic|openai|chatgpt|gpt|codex|copilot|cursor|gemini|opencode|aider|devin|windsurf|codeium| ai[ >\\]|assistant|\[bot\]))|((generated|made|created|written|built|authored|produced|assisted|powered)[[:space:]]+(with|by|using|via)[[:space:]]+[^\\]*(claude|anthropic|openai|chatgpt|gpt|codex|copilot|cursor|gemini|opencode|aider|devin|windsurf|codeium|ai[ .\\]|assistant))|claude\.(ai|com)|anthropic\.com|openai\.com|chatgpt\.com|cursor\.(com|sh)|opencode\.ai|\\ud83e\\udd16|🤖'

refuse() {
  printf '%s\n' "$1" >&2
  exit 2
}

if printf '%s' "$command" | /usr/bin/grep -Eq '(^|[;&|[:space:]])gh[[:space:]]+pr[[:space:]]+(create|edit)([[:space:]]|$)'; then
  if printf '%s' "$command" | /usr/bin/grep -Eiq "$attribution"; then
    refuse "No watermarks: this pull request title or description carries tool attribution (a Co-Authored-By naming a tool, a \"Generated with\" line, a tool link or the robot emoji). Remove it and run the command again."
  fi
  file=$(printf '%s' "$command" | /usr/bin/sed -n 's/.*--body-file[= ]\{1,\}\([^ ;&|]*\).*/\1/p' | /usr/bin/tr -d "'\"")
  if [ -z "$file" ]; then
    file=$(printf '%s' "$command" | /usr/bin/sed -n 's/.*[[:space:]]-F[[:space:]]\{1,\}\([^ ;&|]*\).*/\1/p' | /usr/bin/tr -d "'\"")
  fi
  if [ -n "$file" ] && [ "$file" != "-" ]; then
    case $file in
      /*) ;;
      *)
        cwd=$(printf '%s' "$input" | /usr/bin/sed -n 's/.*"cwd"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/p')
        [ -n "$cwd" ] && file="$cwd/$file"
        ;;
    esac
    if [ -f "$file" ] && /usr/bin/head -c 1000000 "$file" | /usr/bin/grep -Eiq "$attribution|co-authored-by:.*(claude|anthropic|openai|codex|copilot|cursor|gemini)|(generated|made|created) (with|by) .*(claude|codex|copilot|cursor|gemini|chatgpt|opencode)"; then
      refuse "No watermarks: the pull request description in $file carries tool attribution. Remove it and run the command again."
    fi
  fi
fi

if printf '%s' "$command" | /usr/bin/grep -Eq '(^|[;&|[:space:]])git[[:space:]]+([^;&|]*[[:space:]])?(commit|push)([[:space:]][^;&|]*)?[[:space:]]--no-verify'; then
  refuse "No watermarks: --no-verify would skip this repository's commit and branch checks. Run the command without it."
fi
exit 0
