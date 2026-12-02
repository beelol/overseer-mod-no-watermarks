# No watermarks: the commit message check (git's commit-msg hook).
#
# Overseer runs this in its mod sandbox: no network, no other files, and no other programs, so it
# uses shell builtins only. The message is in ./message. It answers {} to let the commit go ahead,
# or {"refuse": "..."} with every reason, so the agent can fix the message and commit again.

IFS= read -r -d '' _input || :   # the hook's JSON input; everything needed is in ./message

nl='
'
reasons=''
refuse() { reasons="${reasons}- $1${nl}"; }

# Patterns live in variables, so [[ =~ ]] reads each as a plain extended regular expression.
blank='^[[:space:]]*$'
conventional='^(feat|fix|docs|style|refactor|perf|test|build|ci|chore|revert)(\([a-z0-9][a-z0-9._/-]*\))?!?: [^[:space:]]'
trailer='^[A-Za-z][A-Za-z0-9-]*: .+'
item='^[[:space:]]*([-*+]|[0-9]+[.)])[[:space:]]'
stopped='[.!?][[:space:]]*$'
attribution_trailer='^[[:space:]]*(co-authored-by|signed-off-by|assisted-by|generated-by|helped-by):(.*)$'
generated_line='(generated|made|created|written|built|authored|produced|assisted|powered|coded|drafted)[[:space:]]+(with|by|using|via|in|through)[[:space:]]'
tools='(claude|anthropic|openai|chatgpt|gpt-?[0-9o]|codex|copilot|cursor|gemini|bard|opencode|aider|devin|windsurf|codeium|tabnine|codewhisperer|amazon q|cody|sourcegraph|assistant|language model|llm|[^a-z]ai[^a-z]|\[bot\]|[^a-z]bot[^a-z])'
links='(claude\.(ai|com)|anthropic\.com|openai\.com|chatgpt\.com|cursor\.(com|sh)|codeium\.com|windsurf\.(ai|com)|opencode\.ai|aider\.chat|devin\.ai|githubcopilot|github\.com/features/copilot|gemini\.google)'

# The message as git will keep it: comment lines and everything below the scissors line dropped.
lines=()
while IFS= read -r line || [ -n "$line" ]; do
  line=${line%$'\r'}
  case $line in
    '# ------------------------ >8 ------------------------'*) break ;;
    '#'*) continue ;;
  esac
  lines+=("$line")
done < message

# Leading blank lines do not count.
while [ ${#lines[@]} -gt 0 ] && [[ ${lines[0]} =~ $blank ]]; do lines=("${lines[@]:1}"); done
subject=${lines[0]:-}
subject=${subject%"${subject##*[![:space:]]}"}

# Git's own messages (merges, reverts, autosquash) keep their form.
generated=no
case $subject in
  'Merge '*|'Revert "'*|'fixup! '*|'squash! '*|'amend! '*) generated=yes ;;
esac

if [ -z "$subject" ]; then
  refuse 'The message is empty.'
elif [ $generated = no ]; then
  if ! [[ $subject =~ $conventional ]]; then
    refuse "The summary line must follow Conventional Commits, type(scope): summary, with a lowercase type such as feat, fix, docs, refactor, perf, test, build, ci, chore or revert and an optional scope, for example: fix(auth): refresh tokens before they expire"
  fi
  if [ ${#subject} -gt 72 ]; then
    refuse "The summary line has ${#subject} characters; keep it to at most 72."
  fi
fi

# The body: everything after the summary, without a final paragraph of trailers (Key: value).
body=("${lines[@]:1}")
while [ ${#body[@]} -gt 0 ] && [[ ${body[${#body[@]}-1]} =~ $blank ]]; do unset 'body[${#body[@]}-1]'; done
end=${#body[@]}
while [ $end -gt 0 ] && [[ ${body[$end-1]} =~ $trailer ]]; do end=$((end-1)); done
if [ $end -gt 0 ] && ! [[ ${body[$end-1]} =~ $blank ]] && [ $end -lt ${#body[@]} ]; then
  end=${#body[@]}   # the trailer-looking lines are not a separate final paragraph
fi
text=' '
for ((i = 0; i < end; i++)); do
  l=${body[$i]}
  [[ $l =~ $blank ]] && continue
  text="$text$l "
  # A list item without its own full stop is still a sentence.
  if [[ $l =~ $item ]] && ! [[ $l =~ $stopped ]]; then text="$text. "; fi
done
plain=$text
for abbreviation in 'e.g. ' 'i.e. ' 'etc. ' 'vs. ' 'cf. '; do plain=${plain//"$abbreviation"/ }; done
sentences=0
for stop in '. ' '! ' '? '; do
  rest=${plain//"$stop"/}
  sentences=$(( sentences + (${#plain} - ${#rest}) / 2 ))
done
if [ "$generated" = no ] && ! [[ $plain =~ $blank ]] && [ $sentences -eq 0 ]; then sentences=1; fi
if [ "$generated" = no ] && [ $sentences -gt 2 ]; then
  refuse "The body has $sentences sentences; keep it to one or two plain sentences saying what changed and why."
fi

# Attribution to a tool, assistant, model or vendor, anywhere in the message.
shopt -s nocasematch
for line in "${lines[@]}"; do
  padded=" $line "
  if [[ $line =~ $attribution_trailer ]]; then
    who=" ${BASH_REMATCH[2]} "
    if [[ $who =~ $tools ]]; then refuse "Remove the trailer \"$line\": commits carry no attribution to a tool, assistant, model or vendor."; continue; fi
  fi
  if [[ $padded =~ $generated_line ]] && [[ $padded =~ $tools ]]; then
    refuse "Remove \"$line\": commits carry no \"generated with\" or similar line naming a tool."
    continue
  fi
  if [[ $line =~ $links ]]; then refuse "Remove the link in \"$line\": commits carry no link to a tool or its vendor."; continue; fi
done
shopt -u nocasematch
LC_ALL=C
for line in "${lines[@]}"; do
  case $line in
    *$'\xf0\x9f'*|*$'\xe2\x9c\xa8'*) refuse 'Remove the emoji: commit messages are plain text.'; break ;;
  esac
done

if [ -z "$reasons" ]; then
  printf '{}\n'
else
  out="This commit message breaks the repository's commit rules (no-watermarks mod):${nl}${reasons}Fix the message and commit again."
  out=${out//\\/\\\\}
  out=${out//\"/\\\"}
  out=${out//$nl/\\n}
  out=${out//[[:cntrl:]]/ }
  printf '{"refuse":"%s"}\n' "$out"
fi
