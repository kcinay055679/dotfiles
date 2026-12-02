---
name: review-agents
description: Run the review agents (architecture, security, tests, coding style, code smells, dataflow, spec vs ticket) in parallel on a diff, branch, PR, commit range or code paths and merge their findings into one ranked report. Use when the user says "run the review agents", "run all reviewers", or asks for an architecture, security or test review of a target.
---

# Review agents

Seven read-only reviewers. Four are throwaway `general-purpose` agents briefed with one prompt from `prompts/`, three run existing skills:

| Reviewer | Runs | Hunts for |
|---|---|---|
| architecture | [`prompts/architecture.md`](prompts/architecture.md) | failure propagation, partial state, divergence from ADRs/docs, module boundaries, hand-rolled code a library already provides, migrations |
| security | [`prompts/security.md`](prompts/security.md) | STRIDE per data flow and trust boundary: authz, injection, SSRF, secrets, DoS, error leaks |
| tests | [`prompts/tests.md`](prompts/tests.md) | coverage map of changed branches, untested failure paths, test smells, compile consistency |
| style | [`prompts/style.md`](prompts/style.md) | The user's coding style (`java-class-style`, its codesmells, comment rule): names by the call-site test, one job and one effect per method, Optional, Spring/jOOQ conventions |
| smells | `review-codesmells` skill | all 56 codesmells.org smells, verified, with clusters and hotspots |
| dataflow | `dataflow-review` skill | component map trigger -> runner -> coordinator -> collaborators: fit, owners, signatures, boundaries, partial state, config, readers |
| spec | `mattpocock-skills:code-review` skill | Standards (repo docs + Fowler baseline) and Spec: diff vs the ticket, missing parts, scope creep, wrong implementations |

The user may name a subset ("only security and tests"); run just those. Paths/directory targets have no ticket: skip spec unless the user gives one.

## 1. Resolve the target

Turn the user's input into a concrete, checkable target before dispatching:

- branch / "this branch" → `git diff <base>...HEAD` in the repo it lives in; base is `main` unless the user names one. Check `git branch --show-current` in the repo the user means; in a multi-repo workspace find the repo whose branch matches.
- PR → `gh pr diff <n>` / its base and head.
- commit range or ref → that range.
- paths / directories → those files as they are now (full-file review, no diff).
- a scope inside a diff ("backend only", "skip the webapp") → narrow with pathspecs.

Run `git diff --stat` on the result. Done when you can state: repo path, exact diff command or path list, and in one or two sentences what the change does (read the commit subjects or the files to get this).

When spec runs and the caller didn't already hand over the ticket text, ask the user to paste it (AskUserQuestion, free text = the paste) and write it to a temp file outside the repo. Done when the ticket file exists or the user says there is none (spec then reports Standards only).

## 2. Dispatch

Read each selected prompt file and send the prompt reviewers plus smells and dataflow in one message as parallel `Agent` calls (`subagent_type: general-purpose`, `run_in_background: true` where supported). Each brief is:

```
Conversation language: <language of the conversation>

<full text of the prompt file>

## Target
Repo: <absolute path>
Scope: <exact diff command or path list>
What the change does: <1-2 sentences>
Key files: <the main changed production files, grouped>
<any user-given focus, e.g. "pay special attention to the sync lock">
```

Pass the prompt text verbatim; add target-specific hints only under `## Target`.

The smells brief replaces the prompt text with: "Invoke the `review-codesmells` skill on the target below and return its full report. If you cannot dispatch subagents, cover its file groups yourself, one after another."

The dataflow brief replaces the prompt text with: "Invoke the `dataflow-review` skill on the target below and run it as a read-only review without the user: step 1 as written; for step 2 skip the grilling and judge every branch against the code yourself, reporting each divergence as a finding with `file:line`, and each branch the code can't decide as an open point; skip step 3. Return the component map as it is and as it should be, then the findings, each ranked High / Medium / Low, with a fit misfit always High, then the open points."

While those run, invoke `mattpocock-skills:code-review` yourself (it dispatches its own sub-agents) with the base as fixed point and the ticket file path. When the target is not checked out as `HEAD`, give it the exact diff command from step 1 to use instead of `<fixed-point>...HEAD`.

## 3. Merge

When all reviewers are back:

1. Verify every Critical/High finding yourself against the cited file:line before reporting it. Drop or downgrade what does not hold, and say so.
2. Merge duplicates found by more than one reviewer into one finding, naming every reviewer that found it. style, smells and spec's Standards axis overlap most.
3. Report one list ranked Critical → High → Medium → Low → Suggestion, each finding with: title, `file:line`, failure scenario, fix, reviewer(s). smells' and dataflow's high/medium/low map to High/Medium/Low; a dataflow fit misfit leads the High group. Lead with each reviewer's one-line verdict.
4. Report spec's Spec axis (ticket vs diff) as its own section after the list, unranked against the rest: a perfect implementation of the wrong thing must not hide below style findings.
5. Add dataflow's component map and its open points as their own section after Spec: open points are questions to the author, not findings.

Done when every reviewer's findings are either in the list, in the Spec or dataflow section, or explicitly dropped with a reason. For turning findings into PR comments, hand over to the `review-comments` skill.
