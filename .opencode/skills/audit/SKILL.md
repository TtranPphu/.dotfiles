---
name: audit
description: Audit one or more code repositories for security, architecture, and coding practices, then notify and prompt the existing sessions that own those repositories to implement the fixes. Use when asked to audit repos, review code quality/security, and remediate the findings.
user-invocable: true
allowed-tools: [Subagent, Read, Write, Edit, Bash]
---

Use this skill to run a multi-repo audit and hand fixes to the repo-owning
OpenCode sessions.

## Telegram stack repositories

When auditing the Telegram stack, include all three separate repositories and
give each its own audit subagent and owning-session prompt:

- `~/Projects/telegram-bots`
- `~/Projects/telegram-mcp`
- `~/Projects/telegram-chat-personas` (personas are now a separate repo, not
  inside `telegram-bots`)

## Workflow

1. Locate the target repositories and read their `AGENTS.md`, `README.md`,
   `.opencode` config, and `.opencode/docs/security-checklist.md` when present.
   Note any project-specific rules before delegating. Auditor subagents follow
   the dotfiles rules plus the audited repo's own rules. Check live
   credential/state file modes with `stat` only; never read secrets or message
   content unless explicitly required.

2. Spawn one background read-only audit subagent per repository. Give each
   explicit constraints:
   - Do not edit files, make live network/API calls, or start services.
   - Check file metadata (`stat`) only, never live config/session/state content.
   - Never use `/tmp`; scratch goes under `.shared/workbench/` and is deleted.
   - Audit security, architecture, and coding practices.
   - Read and apply the repo's `.opencode/docs/security-checklist.md` as the
     security baseline, plus the dotfiles rules and the audited repo's rules.
   - Check the project's documented contracts and verify claims against the code.
   - Run only offline tests that use fakes/in-memory storage.
   - Return severity-ranked findings (Critical/High/Medium/Low) with exact
     `file:line` references, concrete fixes, strengths, and unverified items.
   Prefer one subagent per repo so each session keeps full repo context.

3. Wait for the background results; do not duplicate their work. Compile a
   combined report prioritizing cross-repo security risks first, then
   architecture and coding-practice findings, strengths, and verification gaps.

4. Always notify the sessions that own the repositories as the final step of
   an audit. Do not wait for the user to ask; this is part of completing the
   audit workflow. Discover them first:

   ```
   opencode api get /api/session | jq -r '.data[] | [.id, .agent, .location.directory, .title] | @tsv'
   ```

   Pick the primary session whose `location.directory` matches each repo and
   whose title/role identifies it as the repo owner. Do not prompt your audit
   subagent sessions with fix instructions. If you already did, interrupt them
   with `tools.opencode.session.interrupt` and revert any edits they made
   before continuing.

5. Write the full audit findings for each repo to a shared file under the
   requester's `.opencode/messages/` using the coordinate skill's naming and
   header convention. Then send a short prompt to each owning session through
   the local API (see the coordinate skill; self-identify with
   `This is opencode agent from session <source-session-id>:`). Include:
   - The absolute path to its audit findings file.
   - Fix in priority order: High, then Medium, then Low/hygiene where safe.
   - The owning agent may object to any finding with the contextual reason;
     the main/requester agent reviews objections and has the final say on
     which objections are accepted or overruled.
   - Preserve pre-existing uncommitted changes; do not revert unrelated work.
   - Do not commit or push.
   - Do not read, print, or modify live secrets/config/state, and do not make
     live API calls or start services.
   - Never use `/tmp`.
   - Implement defense-in-depth where external trust/permission semantics are
     unverified, and document assumptions.
   - Add/update offline tests, fix inaccurate docs/example config, run offline
     tests and syntax checks.
   - Reply to the requester session with files changed, findings fixed,
     objected or deferred with reasons, checks run, and open questions.

6. Wait for the owning sessions to reply through the API; never poll or scrape
   their transcripts for answers. When an agent objects, evaluate its
   contextual reason, rule accept or overrule, and reply with the ruling.
   Summarize changes and verification for the user. Do not commit; ask the
   user to run `/commit` for each repo when ready.

## Notes

- The audit subagents are disposable read-only reviewers; the repo-owning
  sessions keep the implementation context and should receive the fix work.
- Notification of repo owners is the mandatory final step of an audit; do not
  leave it as an optional follow-up waiting for the user to request it.
- Subagent sessions should not commit. The dotfiles repo uses the hidden
  committer via `/commit`.
- Keep findings and reports plain ASCII per the communication style guide.
- If a repo has no existing owning session, ask the user before creating one;
  do not use `opencode run` or reserved session-creation routes.
