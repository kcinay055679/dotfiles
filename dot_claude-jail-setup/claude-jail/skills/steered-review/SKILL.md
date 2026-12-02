---
name: steered-review
description: Review a PR or branch: summarize it, settle with the user what the change is really for, judge whether the approach fits that intent, grill each finding's direction, then draft review comments that carry the agreed fixes and ideas.
disable-model-invocation: true
---

# Steered review

The review comments don't just list what is wrong, they steer the author towards the **direction** agreed with the user for each finding. The review first asks whether the main idea is the right one for the **intent**, only then how well it is built. Run the steps in order, each one ends on its completion criterion.

## 1. target

Resolve the target to a PR, its head sha and the commits it really adds (a stale local `main` drags unrelated commits into `main..HEAD`, compare against the PR or a fresh `origin/main`).

Collect the **earlier rounds** on the PR: the posted comments with their thread replies (`curl -s https://api.github.com/repos/<repo>/pulls/<pr>/comments?per_page=100`, review bodies under `/pulls/<pr>/reviews`). The posted text is the source of truth, the user edits drafts before submitting; `pr-reviews/applied/<pr>-*.json` only fills in when the api is unreachable. A comment with `line: null` sits on code that changed since.

Done when: PR number, head sha, the list of commits under review and every earlier comment with its replies are known.

## 2. summary

Tell the user what happened, extremely concise, grammar sacrificed: what the branch adds (per commit: what it does, the key classes/config), then what landed on `main` around it that the change touches or builds on (tickets, one line each, dependency bumps collapsed into one line). When there were earlier rounds, list each earlier comment with its state: addressed / partly / still open / answered by the author (quote the reply). End with the smells spotted on the way (dead config, missing pieces the code refers to, FIXMEs), one line each.

Done when: the summary is shown.

## 3. intent

Load the `grilling` skill and settle with the user what the change is **really** for, before judging the code. Look up the facts yourself first (PR description and the author's comments, ask the user to paste them when `gh` is blocked; ticket, sibling branches, how the result is consumed, deployment: replicas, storage, existing infrastructure in the sibling repos) and put them above the first round. The design tree:
- **goal**: prod feature, poc/demo on the trunk, or step towards a later feature
- **scope**: what the feature has to cover (one instance or many, who uses it, how often, data sizes)
- **constraints**: deployment, existing building blocks to reuse (e.g. an s3 bucket already used elsewhere), security
- **alternatives**: the approaches a senior would weigh for this goal, with your recommended one

An intent point the user doesn't know is an **open intent**: it becomes a question to the author in step 8, and step 4 judges the code against each plausible answer.

Done when: the user confirmed a short intent statement (goal, scope, constraints, preferred approach), open intents listed as such.

## 4. fit

Load the `dataflow-review` skill on the change, with the intent statement from step 3 as the goal. Each misfit it finds becomes an approach-level finding, ranked above every line-level finding.

Done when: every intent point is marked fits / misfits / missing, each misfit with its evidence, and every `dataflow-review` branch is decided or listed as an open intent.

## 5. review

Run the `review-agents` skill on the target. The style reviewer measures against the user's own style, so include it only when every commit under review is authored by the user (`git log --format='%an <%ae>'`), otherwise run every reviewer except style. Hand the ticket text found in step 3 to the spec reviewer instead of asking for it again (write it to a temp file outside the repo); without a ticket, spec reports Standards only. Then go over the code yourself for what the agents can't see:
- runtime config that changes the meaning of the code (container factories, listener modes, profiles, defaults in `application*.properties`)
- facts living in a sibling repo (infra, k8s, gitops), checked in that repo instead of assumed
- tests that pin the buggy behaviour as expected, and tests that cover the fix only on paper (mocked so the failure path never runs)

Verify every finding against the code. A finding that can't be verified is dropped or stated as a question in step 6.

Done when: every finding has a `path:line` on the PR head, a one-line claim and the evidence for it.

## 6. grilling

Load the `grilling` skill and walk the findings with the user. The design tree per finding:
- **direction**: fix it on this branch / comment with a proposed fix / mention as an idea, not a todo / drop
- for a fix or a proposal: which fix, and where it lives (the class that owns the concern, not the nearest catch site)
- what the comment pushes the author towards, when the user's fix and the author's commit overlap

Give your recommended direction for each finding, the user decides. An earlier proposal of yours the user rejects becomes the direction the user names, or an idea.

Done when: every finding has a direction confirmed by the user.

## 7. fixes

Implement the findings whose direction is "fix it on this branch", with tests. Run the affected tests, and for a fix that guards against a failure mode, break the fix once and watch the test fail. Commit only when the user asks.

Done when: the fixes are in the working tree, the affected tests are green and the guarding tests are shown to fail without the fix.

## 8. review comments

Load the `review-comments` skill (it pulls in `writing-voice`) and draft one comment per finding that isn't dropped, anchored on the PR head:
- a comment states the finding, then pushes towards its direction: the agreed fix as the user's own proposal ("why not X?", "i would rather X"), an idea as an idea ("just an idea, ..."), never as a todo
- a finding fixed on the branch gets the comment the author would need to arrive at that fix, the review body may name the follow-up commit in one line
- one concern per comment, repeated concerns get a short order on the later spots
- an approach-level finding from step 4 goes on the line where the approach starts (the class or config key that commits to it), asks whether the author weighed the agreed alternative, and comes first in the draft
- every draft is checked against the earlier rounds from step 1: an ask the author didn't pick up says so ("this is still open from my last comment"), a draft that contradicts an earlier comment names what changed ("i know i said X last time, but that was for ..."), a point the author already answered is only raised again with a reply to that answer

Show the drafts and iterate on the user's corrections. The user's confirmation of the drafts is the go: in the same turn write the draft json per the `review-comments` workflow, then hand the user the `git review-pending <pr>` command to run. A comment reworked after that goes into the draft json right away, and if the draft was already applied (it moved to `pr-reviews/applied/`) the user gets the new text to paste into the pending review instead.

Done when: the draft json holds every comment the user confirmed and the user has the command to apply it.
