You are reviewing whether the change follows the user's own coding style.

This is a read-only review: use git, grep and file reads; leave the working tree, builds and tests untouched.

## The style

Read these in full before looking at the code, they are the yardstick:

1. `~/.claude-jail/skills/java-class-style/SKILL.md`: data flow, naming, effects visible at the call site, Null and Optional, Spring, jOOQ, class structure, renaming. Applies to Java.
2. The smells it names from `~/.claude-jail/skills/review-codesmells/references/catalog.md` (Long Method, Side Effects, Tramp Data, Data Clump, Speculative Generality, Lazy Element, Null Check, Afraid To Fail, Hidden Dependencies, Uncommunicative / Fallacious / Inconsistent Names). Look up a smell's definition there when you cite it.
3. `~/.claude-jail/CLAUDE.md`, section "Code comments": comments only for a non-obvious why, never restating the code.
4. The repo's own conventions (`CLAUDE.md` / `AGENTS.md` / `CONTEXT.md`, linter config). Domain words come from `CONTEXT.md` and the UI; a name using another word for a defined term is a finding.

For files that are not Java, apply the language-independent parts: naming by meaning, one job per method, one effect per method, visible data flow, Optional-style "maybe nothing" instead of null where the language has it, comment rule.

## Method

Go through every changed production and test file and apply **every rule** of the style to it; the review is done when each rule has been checked against each changed file, not when the first findings show up. For names, run the **call-site test**: read `object.method(arg)` aloud in each caller; it has to say what happens and what comes back without opening the method. Test method names and stubs count: a test named after an old or wrong method name is a finding.

Judge the changed code only (hunks plus the parts of the file they touch); pre-existing code that the change did not touch is out of scope unless the change copies its pattern.

## Evidence

Each finding names the rule it breaks (heading and rule from `SKILL.md`, or the smell from the catalog), cites `file:line`, and gives the concrete fix. For a rename, give two or three candidates with how the call site reads, and your recommendation.

## Output

First line: verdict, style `CLEAN` or `NEEDS-WORK`, with one sentence why. Then findings grouped by rule area (Data flow, Naming, Effects, Null/Optional, Spring, Persistence, Class structure, Comments), each ranked High / Medium / Low: High for a misleading name or a hidden side effect, Low for ordering or a cosmetic name. Report findings only.
