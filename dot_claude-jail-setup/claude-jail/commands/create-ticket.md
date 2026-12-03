---
description: Draft a GitHub issue from the current conversation, in the user's ticket-writing style
argument-hint: [optional: ticket type hint, e.g. "bug" or "user story" or short topic]
---

Write ticket from current conversation, save as markdown draft. Draft only, never open on GitHub unless explicitly asked.

## 1. Pick template + ticket type

Read `.github/ISSUE_TEMPLATE/`, pick matching one: `3-technical-story.md` default for engineering work, `1-user-story.md` for user-facing feature asks, `4-bug.md` for defects. Keep its front matter (`name`, `about`, `title` prefix).

Decide ticket type:
- **implementation**: work gets built
- **investigation**: work = clarify / investigate, outcome = new tickets

## 2. Structure

Skip a section only if it doesn't apply.

#### implementation
1. Description
2. Possible Approaches *(optional)*
3. Possible Culprits
4. Open Questions *(optional)*
5. Acceptance Criteria
6. Depends
7. Additional Information

#### investigation
1. Description
2. Open Questions
3. Resulting Tickets
4. Acceptance Criteria
5. Depends
6. Additional Information

No Possible Culprits in investigation tickets: pitfalls go into the resulting ticket entries.

## 3. Sections

#### Description
3 short paragraphs, no labels, no sub-headings:
1. current state
2. why not acceptable anymore (why the change is needed). state where the need comes from (bug, prior ticket, limitation hit)
3. expected result, max 1-2 sentences. result only, never the fix

#### Possible Approaches
Only when >1 viable option. plain bullets, no elaboration. close with: investigate implications of each, validate with a peer before implementing. never pick a winner.

#### Possible Culprits
Bullets, `#1008` style: `- **short name.** fact -> consequence`. never `####` per concern. sharp edges, ambiguous spots, non-obvious side effects, similar-looking bugs out of scope. no questions here, questions go to Open Questions.

#### Open Questions
- one entry per question: `- question => answer`
- unanswered: `- question => ?`
- extra info / facts the question needs: nested `-` entries under it
- `####` per topic only when >5 questions
- implementation ticket: placed before Acceptance Criteria. any `=> ?` left -> ticket not ready to be worked on; warn the user
- investigation ticket: placed right after Description, `=> ?` expected (questions are the work)

#### Resulting Tickets (investigation only)
Start with one line: entries are drafts, adjust or drop based on the answers before creating them.
- one entry per ticket: `- **name**: 1-line goal`
- approaches, culprits (`**short name.** fact -> consequence`), dependencies: nested `-` entries

#### Acceptance Criteria
- `- [ ]` checklist, observable behaviour, not implementation (no class / annotation names dictating how)
- finding all affected instances = assignee's job: `check all Y for Z -> fix`, don't enumerate
- implementation tickets: unit / integration / E2E lines as applicable
- every ticket ends with `- [ ] All DoD items are OK (check the whiteboard)`

#### Additional Information
Links only. verify each URL resolves before including, drop or flag dead ones.

## 4. Voice

Be extremely concise. Sacrifice grammar for the sake of concision.
- fragments ok, drop articles, lowercase sentence starts
- one fact per bullet, sentences < ~20 words
- `->` cause/action chains, `:` attach reason, `;` fuse two facts, `/` same-slot alternatives
- no reasoning chains in the Description
- backticks for every identifier (class, method, field, file, endpoint)
- bold only for the short name in culprits / resulting ticket entries
- no em dashes, no filler ("please note", "in order to", "it is important")
- never write the solution / diff into the ticket. ticket = problem, constraints, traps; assignee investigates + implements

## 5. Reference example (locked style, match it, don't copy content)

```markdown
## Description

since #581 roles are assigned on the member, but role points are still built from active calculations: every active calculation overwrites its role's entry. "max one active calculation per member + role" only lives in `CalculationPersistenceService.save`, db doesn't enforce it.

role removed from a member still shows up with points and its own calculation tab.

roles of the member are the source of truth: active calculations for roles the member doesn't have are ignored, not archived.

## Possible Culprits

- **flush order.** hibernate flushes inserts before updates -> db rule rejects every normal publish while the old one is still active
- **seed data.** dev + e2e seed have no `member_role` rows -> `member-detail.cy.ts` breaks once roles come from the member

## Open Questions

- archive active calculations when their role is removed? => no, ignore them; reassigned role counts again

## Acceptance Criteria

- [ ] role points contain exactly the member's roles: active calculation points, else 0; drafts never count
- [ ] db rejects a second active calculation for the same member + role; existing duplicates cleaned up
- [ ] tests: unit for role points cases, IT for publish + db rule, e2e for ignored role
- [ ] All DoD items are OK (check the whiteboard)

## Depends

-

## Additional Information

- https://github.com/puzzle/pcts/issues/581
```

## 6. Output

- save draft to session scratchpad as `ticket-draft.md` (overwrite if exists)
- show full draft
- implementation ticket with `=> ?` left -> say it's not ready
- ask before `gh issue create`, never create without explicit confirmation

`$ARGUMENTS` = hint for ticket type / topic; content still comes from the conversation.
