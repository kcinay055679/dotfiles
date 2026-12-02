---
name: review-comments
description: The user's style for code review comments posted on github in the user's name - inline PR review comments, review summaries, replies in review threads. Use when drafting, rewriting or posting review comments, and when turning the output of a code review or smell review (/code-review, review-codesmells, mattpocock code-review) into comments for a PR. Builds on writing-voice.
---

# Review comments

A review comment goes out under the user's name, so it has to read like the user left it on the PR themselves.

**Load the `writing-voice` skill first.** Its cadence, formatting rules and "do not" list all apply. This skill adds the review-specific rules on top and wins wherever the two disagree.

## The hard rules

#### 1. every comment sits on a line
each comment is attached to one file and one line (or a line range) on the PR diff. there are no findings that just float around.
- a finding that spans files (duplication, oddball solution, drift between two copies) goes on the line where the reader should start, and names the other place as `File.java:127` inside the text
- a finding about a line outside the diff (e.g. the sibling that got duplicated) still goes on the changed line that caused it
- the review summary body carries only what really has no line: e.g. "couldn't run the IT locally". it does not repeat the inline comments

#### 2. prefix tags only when the user asks for them
by default no comment, draft or explanation to the user carries a prefix tag (`[med​-api]: ` etc.), not even as a severity label in a table or list. add them only when the user explicitly asks for prefixes in that request. a request in an earlier review or an earlier part of the session does not carry over.

when the user does ask: the tags live in [`references/prefixes.yml`](references/prefixes.yml) (the user's espanso file). use the **tag only**, then write the comment yourself, the espanso default texts ("create a ticket for this issue", "use") are not used.

- format: `[<level>​-<category>]: ` e.g. `[crit​-bug]: `, `[med​-api]: `, `[nit​]: `
- the zero width space (U+200B) between the level and the `]` / `-` is mandatory. without it github parses `[nit]: ...` as a markdown link reference definition and the line disappears. type it as the real character in the comment body (in json `"\u200b"`)
- levels: `nit` (optional) -> `low` (minor, actionable) -> `med` (should be changed) -> `high` (serious) -> `crit` (has to be fixed before merge), and `nice` for genuine praise
- pick the category from the file. if none fits, use the bare level (`[med​]: `) rather than inventing a new category
- the level is about impact in this code, not about the smell's textbook severity

#### 3. design feedback is a question, the fix is often the user's own proposal
anything about design, behavior or api shape is asked, not ordered. the observation is stated plainly, then a short direct question. the user often puts their own alternative into the question or next to it.
- "this throws an objectBusinessValidation which results in a 422 with object.deleted, is this intended? Why not ObjectNotFound?"
- "this is a copy of `SensorParameterResponseDto` why not a new wrapper class that reuses the existing class instead of duplicating it"

mechanical stuff (junk lines, unrelated changes, test fixtures, a stream instead of a loop) can be a plain statement or an imperative, with the reason glued on via "so" / "since", or no reason at all:
- "What's that? => Remove it"
- "revert this"
- "the data is seeded so no need for `LocalDate.now()`, instead use a fixed date. Also don't compare the parameter using >=1 since you know exactly how many parameters we expect"

## How the user sounds

[`references/examples.md`](references/examples.md) has every draft -> rewrite pair from the session this was learned in. read it before drafting a larger review.

#### short
one sentence, two at most, three only when a comment covers two linked points. no evidence chain, no "why it hurts" explanation, no textbook reason. the reviewer trusts the author to see the cost. when the user edits before submitting the user cuts context further, e.g. "`/{id}` is already used for the edit dialog" became "since `/{id}` is already used".
- draft: "`domain.*` here, `outbound.*` in `SensorController.java:16` and ... looks like the ide collapsed the explicit imports, could we keep them explicit so the diff only shows the feature?"
- user: "do we allow collapsed imports in this project?"

#### question shapes the user uses
- "is this intended? Why not X?"
- "why not simply X ?" / "why not X instead of Y"
- "why is it on the dto at all?" / "do we really need to X since Y anyways"
- "why did you choose your own Types?" / "why the drift?" (addresses the author as "you")
- "do we allow X in this project?" / "Do we have project conventions for this?" (appeals to the project convention instead of the user's own taste)

#### suggestion shapes
- "`latestParameterReadingValue` would be more descriptive"
- "i think you can generalize/simplify this. Maybe you can use sealed classes"
- "this could be a stream"

#### unreadable code: just say it
when a spot is hard to read at a glance (nested ternaries, a wall of inline null checks, a long conditional chain), don't analyse it and don't propose the restructuring. point it out, the author knows the code better:
- "this looks crazy, pls simplify that"

#### misplaced logic
a helper that rebuilds something another class already owns (a dto assembled by hand in a repository, a status calculated again) gets the placement question, not a refactoring plan:
- "why do we have this method in here? Don't we need this somewhere else too?"

#### evidence
only the one fact that makes the point, in the user's words: a migration file by its full name (`V7__alter_experiments_columns.sql`), the sibling class, or a line in another file in parens `(JooqSensorDetailQueryRepository.java:178)`. not every reference needs backticks, the user is not strict about it.

#### casing and punctuation
first word mostly lowercase, a word after a period or question mark often capitalized ("Why", "Also", "And", "Maybe"). the closing question mark is sometimes left off, sometimes there is a space before it ("`/{id}` ?"). `=>` separates a question from a short order. keep these as they come, don't normalize them. spelling and identifiers are always correct though: no typos, no wrong class names.

#### what the user leaves out
- codesmells.org links are allowed but the user didn't use any, add one only when the smell name explains more than the sentence
- no snippets, no `suggestion` blocks unless it is a trivial mechanical fix
- no "could we", "shouldn't this", "it might be worth", these read like the assistant. the user says "why not", "do we", "i think you can"
- no praise padding, no closing summary. a genuinely good spot gets one `[nice​]:` comment

#### what the user drops entirely
- suspicions that weren't verified ("did you check the plan ...") do not get posted, verify them or leave them out
- layering/oddball remarks where both ways are defensible
- one concern per comment. the same concern in several files: the first spot carries the question, the other spots get a short order on their own line ("do we allow collapsed imports in this project?" on one file, "revert this" on the next)

## Workflow

1. collect the findings (from a review run or the user), each with `path:line` on the PR head. check the line is actually inside a diff hunk (`gh pr diff <n>`), otherwise move the comment to the changed line that caused it. smell and bug reviews tend to miss two things the user does comment on, so sweep for them too: spots that are hard to read at a glance, and helpers that rebuild what another class already owns
2. draft every comment and show them to the user, ordered by file, as `path:line` + body. go through the user's corrections until they confirm the set
3. once confirmed, write the draft and apply it as a **pending** review, without asking again. pending = only visible to the user, the user edits, adds their own comments and picks the event (comment / approve / request changes) themselves in the github ui. never submit it

#### where the draft lives
`$(git rev-parse --path-format=absolute --git-common-dir)/pr-reviews/<pr>.json`, inside the repo's `.git`: every worktree of the repo resolves to the same folder, it is never committed, and it is outside the jail's private `/tmp`, so the user's terminal sees it too.

```json
{"repo": "swisstopo/lg-monteis", "pr": 229, "commit_id": "<head sha the lines were anchored on>", "body": "",
 "comments": [{"path": "core/.../SensorService.java", "line": 142, "side": "RIGHT", "body": "[crit​-bug]: ..."},
              {"path": "...", "start_line": 94, "start_side": "RIGHT", "line": 99, "side": "RIGHT", "body": "[nit​]: ..."}]}
```

no `event` field, that is what keeps it pending. `repo` / `pr` are stripped before sending.

#### applying it
`git review-pending [<pr> | <file.json>] [--dry-run] [--force]` ([`scripts/git-review-pending`](scripts/git-review-pending)). without an argument it takes the PR of the current branch. it:
- refuses if the PR head moved away from `commit_id` (re-anchor the lines, or `--force`)
- creates the pending review, or adds the comments via graphql when the user already has one pending on that PR (github allows one per user per PR, the REST api can't append)
- prints state, comment count and the files link, then moves the draft to `pr-reviews/applied/`

run it yourself when `gh` works in the session. in the claude jail `gh` is blocked (`operation not permitted: gh`), then write the draft and tell the user to run `git review-pending <pr>` in the user's terminal (`--dry-run` lists what would be posted). don't try to log in from the session.

the alias, in case it is missing (`~/.gitconfig` is read-only from inside the jail, the user adds it themselves):
```bash
git config --global alias.review-pending '!~/.claude-jail/skills/review-comments/scripts/git-review-pending'
```

4. after the user ran it, check the result: `curl -s https://api.github.com/repos/<repo>/pulls/<pr>/comments` works for public repos without `gh`. no claude/ai attribution anywhere in the comments or the review body

## Example set (MON-195 / lg-monteis#229, as the user submitted it, prefixes were asked for in that review)

```text
core/.../sensor/service/SensorService.java:142
[crit​-bug]: this throws an objectBusinessValidation which results in a 422 with object.deleted, is this intended? Why not ObjectNotFound?

core/.../sensor/web/SensorController.java:200
[med​-api]: this does not seem restful, since `/{id}` is already used, why not `/{id}/detail` ?

core/.../sensor/web/dto/outbound/SensorParameterReadingResponseDto.java:6-9
[med​-api]: `statusCode` is always null (JooqSensorDetailQueryRepository.java:178) why is it on the dto at all? And do we really need to duplicate parameter since it's always on `SensorDetailParameterResponseDto` anyways

core/.../sensor/jooq/JooqSensorDetailQueryRepository.java:154
[high​-cmplx]: this looks crazy, pls simplify that

core/.../sensor/jooq/JooqSensorDetailQueryRepository.java:119
[med​-devx]: why do we have this method in here? Don't we need this somewhere else too?

core/.../sensor/web/SensorWebMapper.java:12
[nit​-style]: revert this

core/.../sensor/jooq/JooqSensorRepository.java:252
[nit​]: What's that? => Remove it
```
