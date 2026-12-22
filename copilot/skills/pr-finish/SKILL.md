---
name: pr-finish
description: "Use only when the user explicitly invokes /pr-finish to simplify, publish, and own a pull request through merge. Accept an optional PR reference. Do not auto-run after implementation."
disable-model-invocation: true
---

# PR finish

Own the pull request (PR) from implementation through merge.
Use this skill only after explicit invocation. Do not run it after every implementation.
The invocation grants publishing, replies, thread resolution, retries, and automatic merge when gates pass.
It does not grant unrelated actions. Follow applicable higher-priority restrictions and runtime or tool approvals.
An optional PR reference selects the target: `/pr-finish <PR reference>`.

## Start and own the PR

1. Use the optional reference. Otherwise identify the PR for the current branch or checkout.
   If the target is ambiguous, ask only for the information needed to identify it.
2. Read the PR description, full diff against the intended base, existing commits, status, and policies.
   Use the merge base to understand the whole change, not only the latest commit.
   Preserve existing user changes and do not overwrite unrelated work.
3. Record the PR reference, base, head revision, open findings, and gate state.
   Keep that record current across waits and handoffs. Include the next action and its owner.
   If a required tool is unavailable, state the blocker and what remains unverified.
4. If no PR exists, publish one for the current branch after simplification.
   If it exists as a draft, mark it ready when the work is ready for review.
   Keep its description current. Push updates as needed to publish and maintain the PR.
   Do not force push unless explicitly authorized. Never bypass repository policies or required approvals.

## Simplify the whole PR recursively

1. After implementation, review every changed file and the interactions between them.
   Include tests, documentation, configuration, and generated or duplicated code when they are part of the change.
2. Find safe simplifications: redundant steps, duplicate logic, unnecessary abstractions, and confusing names or control flow.
   Preserve requirements, behavior, compatibility, error handling, and tests that protect them.
   Do not simplify unrelated code or create unrelated churn.
3. Make safe simplifications, then run the relevant tests and checks.
   If a change requires a design or architecture decision from the user, record it and ask.
   Keep independent work moving while waiting, if possible.
4. Start another whole-PR pass after each set of edits. Re-read changed and dependent code.
   Repeat until a pass finds no safe simplification. Do not stop after merely finding no easy changes.
5. For a no-op pass, verify the full diff and its interactions were reviewed, not just the latest edit.
   Check for redundant code, unnecessary abstractions, and duplicate tests without dropping required behavior.
   Record what was checked and why remaining complexity is necessary, unsafe to change, or outside scope.
   If that evidence is absent, continue the pass. If a design decision blocks a simplification, keep it open.
6. Before publishing, check the final diff and rerun the relevant tests after the last edit.
   After review feedback or any new push, re-review the entire PR and repeat simplification passes.
   Recheck comments, approvals, and gates after each push and head revision change.

## Own comments and reviews

1. Read all comment and review threads, including prior replies and resolved threads.
   A zero-comment snapshot is not enough. Check that the tool and PR revision are correct.
   Re-read after updates. Track unresolved and disputed findings separately from new feedback.
2. Address valid findings with code or evidence. Run relevant checks and identify the resulting revision.
   Reply in the original thread with what changed and which evidence supports it.
   Resolve only addressed comments with verified code or evidence.
3. Leave disputed or unverified reviewer claims open. Do not dismiss them merely to clear a gate.
   Explain the disagreement or missing evidence and seek reviewer confirmation when appropriate.
   Only the reviewer or another authorized party may waive a required review when policy allows it.
4. Distinguish comments from review approvals. No comments does not imply approval.
   All builds green does not imply approval, and an approval does not imply all comments are addressed.
   Request re-review after meaningful updates when required or appropriate.
5. Do not ask for approval for retries, ordinary merge conflicts, or non-design and non-architectural decisions.
   Resolve conflicts without discarding either side's intended changes. Preserve code, rerun checks, and re-review the PR.
   Ask for a user decision only when architecture or design remains genuinely undecided.
   Do not treat reviewer approval or another external human action as a decision the user can make for them.

## Own gates through merge

1. Discover current required gates and blocking policies on the forge. Use any installed forge-specific gate skill for provider rules.
   Only blocking policies determine readiness. Informational checks are not merge blockers.
   Do not treat a green snapshot as sufficient: verify policies, approvals, merge conflicts, and the current revision.
2. Retry confirmed transient failures and rerun checks tied to an outdated revision when appropriate.
   Diagnose persistent failures, fix those within scope, and rerun the relevant checks.
   Keep a failure record with evidence and retry status. Never bypass, disable, or weaken a policy.
3. When all blocking gates pass, required review approvals are present, and the PR is mergeable, merge automatically.
   Respect runtime and tool approvals, repository policy, and explicit higher-priority restrictions.
   Verify the merge result and report it. Do not claim success from a queued or pending operation.
4. Pause only when the user's architectural or design decision, reviewer approval, or another external human action is required.
   Distinguish user decisions from other people's actions. Tell the user exactly what is needed and who must act.
   Keep ownership and wait state. Resume when the blocker clears or the user responds, if the runtime allows it.
   If the runtime cannot wait, preserve a current handoff with the PR, blocker, owner, and next action.

## Examples

- `/pr-finish`
- `/pr-finish <PR reference>`
