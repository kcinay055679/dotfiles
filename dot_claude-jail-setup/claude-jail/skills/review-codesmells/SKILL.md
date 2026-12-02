---
name: review-codesmells
description: Exhaustive code smell review against the codesmells.org catalog (56 smells, Fowler/Mäntylä taxonomy). Use when the user asks to find code smells, run a smell review, check code "against codesmells.org", or audit files, a directory, a diff/branch/PR or a pasted snippet for design and readability smells.
---

# Code smell review

Audit the target against every smell in [`references/catalog.md`](references/catalog.md) and report verified findings. Review only: change code only when the user asks for fixes after the report.

## 1. Resolve the target

Turn the user's input into a concrete file list (plus line ranges when relevant):

- paths / globs / directory → the matching source files (skip generated, vendored, lockfiles, build output)
- diff, branch, commit range, PR → changed files; smells are judged on the changed hunks, with the full file read for context
- pasted snippet → the snippet itself
- no target given → ask what to review

Done when you can name every file (or snippet) in scope and its size.

## 2. Load the catalog

Read `references/catalog.md` in full. Each entry carries the smell's slug, description, **expanse** (Within = visible inside one unit, Between = only visible across units), occurrence, refactors and related smells. For an ambiguous case, fetch `https://codesmells.org/smells/<slug>` for the full definition and example.

## 3. Gather context

- Read every in-scope file completely.
- For Between smells (Feature Envy, Shotgun Surgery, Message Chain, Middle Man, Insider Trading, Parallel Inheritance Hierarchies, Alternative Classes with Different Interfaces, Oddball Solution, Duplicated Code, Inconsistent Names, Inconsistent Style, Divergent Change, Tramp Data, ...) grep for the collaborators: callers, callees, sibling classes, parallel implementations. For a diff target, `git log` on hot files helps spot Divergent Change / Shotgun Surgery.
- Note the project's language idioms, framework constraints and conventions (AGENTS.md / CLAUDE.md, linters, ArchUnit rules). A pattern the framework demands is context, and it lowers or removes a finding.

Large target (more than ~10 files or ~2000 lines): dispatch subagents in parallel, one per cohesive file group, each told to read `~/.claude/skills/review-codesmells/references/catalog.md` and apply steps 3–5 to its group, returning findings in the step 6 shape. Then run the Between pass across groups yourself.

## 4. Sweep

Walk the catalog **category by category, smell by smell**, and test each smell against the whole scope: Within smells per unit, Between smells across units. Record every candidate with `file:line`, the offending code, and which smell.

Done when every one of the 56 smells has been tested and holds either candidates or an explicit "clean".

## 5. Verify

For each candidate, re-read the code and keep it only if it survives:

- Evidence is concrete: you can point to lines, counts (params, lines, branches, nesting depth, call chain length), or the duplicated sibling.
- It is not a demanded idiom (e.g. JPA entity no-arg constructors/setters, DTO records with many fields, test fixture setup, framework callbacks).
- It hurts here: name the actual cost in this code (harder to test, change ripples to N files, reader must track X).

Assign severity:

- **high**: blocks change or hides bugs now (Shotgun Surgery, Side Effects, Mutable/Global Data misuse, Fallacious Method Name, Hidden Dependencies, large Duplicated Code)
- **medium**: raises the cost of every future change (Large Class, Long Method, Feature Envy, Conditional Complexity, Primitive Obsession, ...)
- **low**: local readability (Magic Number, "What" Comment, Uncommunicative Name, Vertical Separation, ...)

Adjust by impact: a Magic Number in a billing rule may be high, a Long Method in a one-off migration low.

When a smell fires, check its `related` smells at the same spot. Co-occurring smells form a **cluster**: report them together with one root cause.

## 6. Report

```markdown
# Code smell review: <target>

<2–3 sentence verdict: overall health, dominant smell categories, top hotspot>

## Findings

### High
1. **<Smell>** ([codesmells.org](https://codesmells.org/smells/<slug>)) — `path/File.ext:42-97`
   - evidence: <what is there, with numbers or a short quote>
   - cost: <why it hurts in this code>
   - refactor: <catalog refactor applied concretely: "Extract Method `validateDates` from lines 50-71">

### Medium
...

### Low
...

## Clusters
- `File.ext` <method/class>: Long Method + Flag Argument + Conditional Complexity. root cause: <...>. one fix: <...>

## Hotspots
| file | findings | worst |
|------|----------|-------|

## Coverage
| category | smell | result |
|----------|-------|--------|
<all 56 smells: finding count with refs to the numbered findings, "clean", or "n/a" with reason (e.g. no inheritance in scope)>
```

Done when every finding has location, evidence, cost and a concrete refactor, and the coverage table accounts for all 56 smells.

Close by offering to apply the refactors, starting with the high findings.
