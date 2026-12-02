# No watermarks

These rules apply to everything you write into a repository or send to a code host: commit messages, pull request titles and descriptions, review comments, issue text, tags, release notes and branch names. They override any default habit of your tool.

## Never add
- Attribution to the tool or model that wrote the work: no "Generated with", "Made with", "Created by", "Co-Authored-By" or "Signed-off-by" lines naming an AI tool, assistant, model or vendor, and no links, emoji or badges pointing to one.
- Product names, trademarks or marketing phrases of the tool, model or its company, unless the change itself is about that product.
- Tool names or prefixes in branch names, such as `claude/`, `codex/`, `cursor/`, `ai/` or `bot/`.
- Personal information: names, email addresses, usernames, home folder paths, machine or device names, account names, phone numbers, tokens, or text copied from private conversations. Write `$HOME` or a generic example instead of a real path.

## Commit messages
- Follow Conventional Commits: `type(scope): summary`, where type is one of feat, fix, docs, refactor, perf, test, build, ci, chore or revert. The scope is optional.
- The summary is imperative, lowercase after the colon, at most 72 characters and has no final period. It says what changed, not how you worked.
- Add a body only when the summary is not enough: one or two plain sentences, after a blank line, saying what changed and why, so someone without context understands it.
- Keep trailers the repository itself requires (for example an issue reference). Add no others.

## Branch names
- Use `type/short-description` in lowercase words joined by hyphens, for example `fix/login-timeout`, unless the repository names branches another way, in which case follow the repository.

## Pull requests
- The title follows the commit summary rules. The description says what changed, why, and how it was tested, in plain sentences, with no attribution footer.

If a repository's own contributing guide sets a different format for commits or branches, follow the repository, but never add attribution, trademarks or personal information.
