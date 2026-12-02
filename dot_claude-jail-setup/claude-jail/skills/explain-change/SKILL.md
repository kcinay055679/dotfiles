---
name: explain-change
description: Guided, question-by-question walkthrough of a ticket, branch or PR until the user understands what broke and what the change does; ends with a summary.
disable-model-invocation: true
---

# Explain change

Teach, don't dump. The user learns by answering one small question at a time.

## 1. Pin the target

- Resolve the branch/PR and its base (usually `main`). Read code only via `git show <ref>:<path>` / `git diff <base>...<ref>`, never the working tree: the checkout may be another branch.
- Ask (AskUserQuestion) whether the user can paste the ticket description / investigation doc. Free text = the paste.
- Done when: target ref, base ref and ticket text (or "none") are fixed.

## 2. Ground truth

- Cross-check every claim in ticket/PR/doc against the code at the pinned refs. Note contradictions; they become teaching points, not silent corrections.
- Label each claim *verified* (code/config cited `file:line`) or *inferred* (framework defaults, reasoning). Say which in the walkthrough.
- Done when: every claim has a label.

## 3. Base knowledge

- Ask the user's familiarity with each key technology the change touches (one question, multiSelect or per tech: none / basics / solid).
- From then on, gloss every term above the user's level in parentheses on first use per step: `PARTITION (sub-queue, read by one thread in order)`.

## 4. Walkthrough

- Build a chain of steps: old behaviour on base → failure → what the change fixes → what it still does not fix.
- One concept per AskUserQuestion. Options: `I got that` / `Not clear`; free text ("Other") is the user's own understanding or a question.
- `Not clear` → re-explain from a different angle (flattened pseudo-code of the real flow, concrete numbers), smaller step, ask again.
- Free text → answer it fully (code, trade-offs), then resume the chain where it stopped.
- Every 2-3 steps, a check question: multiple choice with plausible wrong answers (e.g. "a few ms / ~60 s / ~10 min"). Wrong pick → explain why, re-check.
- Done when: chain ends and last check answered correctly.

## 5. Summary

Final message, extremely concise:
- what happened (root cause chain, `file:line`)
- what the change fixes, what remains open
- each of the user's questions + condensed answer
- claims from the ticket that turned out wrong
