# No watermarks: the branch name check (git's reference-transaction and pre-push hooks).
#
# Overseer runs this in its mod sandbox with shell builtins only. ./git-input holds what git gave
# the hook: "old new ref" lines for a reference transaction, "local-ref local-oid remote-ref
# remote-oid" lines for a push. A new local branch, or a pushed branch, whose name starts with a
# tool's prefix is refused. Existing branches can still be updated and deleted.

IFS= read -r -d '' _input || :

nl='
'
reasons=''
shopt -s nocasematch
prefixes='^(claude|codex|cursor|ai|bot|copilot|openai|anthropic|gpt|chatgpt|gemini|opencode|devin|aider|windsurf|codeium|cody|llm|assistant)[/_-]?[0-9]*/'
while read -r a b c d _ || [ -n "$a" ]; do
  [ -z "$a" ] && continue
  name=''
  if [ -n "$d" ]; then
    # pre-push: refuse sending a branch to a name with a tool prefix (deleting one is fine).
    case $b in *[!0]*) ;; *) continue ;; esac
    case $c in refs/heads/*) name=${c#refs/heads/} ;; esac
  else
    # reference-transaction: refuse creating such a branch.
    case $a in *[!0]*) continue ;; esac
    case $b in *[!0]*) ;; *) continue ;; esac
    case $c in refs/heads/*) name=${c#refs/heads/} ;; esac
  fi
  if [ -n "$name" ] && [[ $name =~ $prefixes ]]; then
    reasons="${reasons}- ${name}: branch names carry no tool prefix such as claude/, codex/, cursor/, ai/ or bot/. Use type/short-description, for example fix/login-timeout.${nl}"
  fi
done < git-input

if [ -z "$reasons" ]; then
  printf '{}\n'
else
  out="This branch name breaks the repository's branch rules (no-watermarks mod):${nl}${reasons}Choose another name and try again."
  out=${out//\\/\\\\}
  out=${out//\"/\\\"}
  out=${out//$nl/\\n}
  out=${out//[[:cntrl:]]/ }
  printf '{"refuse":"%s"}\n' "$out"
fi
