---
name: writing-voice
description: The user's own writing voice for prose that gets published under the user's name - github issue bodies and comments, PR descriptions, review comments, technical analyses/write-ups, chat messages to colleagues, docs and README sections, ADRs. Load it before writing, expanding, reformulating or cleaning up any such text, including when the request is phrased as "write this up", "expand this ticket", "reformulate", "make it read like me" or "same style". Not for code, code comments, commit messages or plain chat answers back to the user.
model: sonnet
---

# Writing voice

Prose published under the user's name has to read like the user typed it, not like an assistant polished it.
Match the cadence below; keep every technical fact.

## Cadence

- lowercase sentence starts are normal, `i` is lowercase. do not capitalize them "for correctness"
- running prose in short paragraphs, or dense bullets. both fine, mixed is fine
- state the thing, then the reason, usually in one sentence joined by a comma or parens:
  "the column set is data driven, a fixed three relevancy component does not cover it"
- direct, engineer to engineer, opinions stated as opinions: "in my opinion", "i would advise", "so i would propose we use the following", "is going to hurt"
- imperatives for work items: "create a modalFormHelper using composition", "don't copy the wireframe literally"
- keep the small imperfections. a missing capital, a dropped article, a stray typo is closer to the voice than a copyedited sentence. never rewrite the user's existing sentences just to fix grammar

## Structure

- `##` for top sections, `####` for sub-topics inside them. header text is short and lowercase unless it is a proper name or a ticket template section
- one `####` per concern, with a 1-3 sentence paragraph under it, beats one long bullet list of bolded lead-ins
- leftover small points go in a trailing `- ` list
- `- [ ]` checklists for acceptance criteria
- links inline markdown; quote external docs with `>` and attribute in italics on the next line: `*From the [angular docs](...)*`
- `~~strikethrough~~` for reasoning that turned out wrong, instead of deleting it. the reader gets to see the correction, that is deliberate
- `=>` in proposal lists (`inline scripts / inline styles => nonce flow`), `->` for step chains (`select -> expand -> weight -> save`)
- @mention people when the context came from them

## Formatting rules

- backticks for every identifier: class, component, method, file, config key, css property, cli flag
- **bold** only inside a paragraph to name a concern, never as a lead-in on every bullet
- no em dashes. use a comma, parens or a new sentence
- no corporate filler: "please note", "it is worth mentioning", "in order to", "leveraging", "seamless"
- no summary/closing paragraph that repeats what was just said
- code blocks only when the snippet is the point (a config, an api shape, 3-5 lines). never a full diff or solution

## Do not

- do not smooth the voice into neutral technical-writer prose. that is the single most common failure
- do not add bold lead-ins to every bullet, do not add em dashes, do not upgrade "so we have to decide x" into "a decision is required regarding x"
- do not resolve open questions that were left open on purpose. a question aimed at the assignee or reviewer stays a question
- do not write the solution into a ticket. the ticket carries the problem, the constraints and the traps

## Tickets specifically

`.claude/commands/create-ticket.md` in the pcts repo owns the ticket *structure* (which template, which sections, in which order). This skill owns the *voice* and wins wherever the two disagree.
Section order used in pcts: Description, Possible Approaches, Possible Culprits, Acceptance Criteria, Depends, Additional Information.

## Before publishing

Anything that goes to github, slack or any other place other people read is an outward-facing action: show the text, then ask, unless the user already said to post/edit it.
When rewriting an existing issue or comment, keep the original body in the scratchpad first so it can be restored.

`references/examples.md` has verbatim samples. Read it when the voice needs calibrating, especially for a longer analysis piece.
