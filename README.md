# No watermarks

A mod for [Overseer](https://beelol.github.io/overseer-site/), a Mac app for running coding agents. It keeps agents' commits, pull requests and branch names plain.

To install it, open the Mods menu in Overseer, choose **Install from GitHub…** and enter `github.com/beelol/overseer-mod-no-watermarks@v1.2.0`. It starts on for agents and for Overseer itself.

## What is enforced, and where

| Rule | Claude Code | Codex | OpenCode |
|---|---|---|---|
| Commit messages: no tool attribution, Conventional Commits, summary at most 72 characters, body of at most two sentences | enforced (git `commit-msg` hook) | enforced (git `commit-msg` hook) | enforced (git `commit-msg` hook) |
| Branch names: no tool prefix (`claude/`, `codex/`, `cursor/`, `ai/`, `bot/` and similar) | enforced (git `reference-transaction` and `pre-push` hooks) | enforced (same hooks) | enforced (same hooks) |
| Pull request title and description: no tool attribution | enforced (Claude Code `PreToolUse` hook on `gh pr create` and `gh pr edit`) and Claude Code's own attribution switch | instructed only | instructed only |
| No trademarks or personal information in what agents write | instructed only | instructed only | instructed only |

- **Git hooks:** Overseer points the agent's git commands at a private hook folder for the run (through git's environment-carried configuration, so no repository or global config is written). The checks in `hooks/` run in Overseer's mod sandbox: no network, no files but the message or ref list, a time limit. A refused commit or branch prints every reason, so the agent fixes it and tries again. The repository's own hooks still run afterwards. Git's own merge, revert and autosquash messages are left alone. `git commit --no-verify` skips the `commit-msg` hook; on Claude Code the `PreToolUse` hook refuses `--no-verify`.
- **Claude Code:** `claude-settings.json` turns off Claude Code's commit and pull request attribution and installs `pr-guard.sh` as a `PreToolUse` hook for Bash commands. It refuses `gh pr create` and `gh pr edit` whose title, body or `--body-file` carries a Co-Authored-By naming a tool, a "Generated with" line, a tool link or the robot emoji.
- **Where nothing is enforced:** Codex and OpenCode have no hook Overseer can use to read a pull request command before it runs, so there the pull request rules are instructions to the model. Pull requests opened through a tool other than `gh` (a web page, an MCP server) are not checked on any harness.
- **Every harness:** `rules.md` goes into the system prompt with the full writing rules.

## License

Licensed under either of:

* MIT License ([LICENSE-MIT](LICENSE-MIT) or <http://opensource.org/licenses/MIT>)
* Apache License, Version 2.0 ([LICENSE-APACHE](LICENSE-APACHE) or <http://www.apache.org/licenses/LICENSE-2.0>)

at your option. Copyright (c) 2026 STATION 42 INTERACTIVE LLC.

There is no third-party content: every file here was written for this mod.

Unless you explicitly state otherwise, any contribution intentionally submitted for inclusion in the work by you, as defined in the Apache-2.0 license, shall be dual licensed as above, without any additional terms or conditions. Each commit carries a DCO `Signed-off-by:` line; see [CONTRIBUTING.md](CONTRIBUTING.md).
