---
name: code-comments
description: The user's rules for code comments in any language (Java, TS, HTML, SCSS, SQL, properties, YAML). Use before writing, editing, reviewing or cleaning up a code comment or Javadoc.
---

# Code comments

A comment is a **why** for something **unusual**: code a reader would otherwise "fix", question, or get wrong. Everything the code, a name or the framework already says stays uncommented.

## When a comment earns its place

Comment only when the code deviates from the obvious and the reason is invisible in it:

- workaround for a framework, library or external-system quirk (`ShedLock can only take a lock, not tell if held`)
- security choice (`url may be signed, RestClient's messages would log it`)
- resource or ordering trap (`opened last: header failure leaves no S3 connection open`)
- product or architecture decision, with its source (`(PO)`, `MON-196 FR2.9`, ADR name)
- deliberate tolerance of bad data or failure (`one unsavable document must not block the others`)

Test each candidate: would a competent reader of this file change the code without it? No => drop the comment. Unsure => drop it.

Uncommented: contracts and parameter meanings, field or column descriptions, defaults, plain Spring/Angular behaviour, anything that restates a class, method or variable name.

## Style

Telegraphic. Shortest form that keeps the reason.

- fragments, lowercase, no articles, one line where it fits (<= 100 chars)
- symbols over words: `=`, `=>`, `!=`, `<`
- reason after a colon or comma: `no retry, stream readable once`
- ticket/PO/ADR refs only when they are the reason
- `//` line comments (`#` in properties/YAML, `--` in SQL, `<!-- -->` in HTML); Javadoc and `@param` docs only when the user asks, a needed why goes into a `//` line instead

## Scope

- touch only comments the current change adds or edits; comments that existed before stay unless the user asks
- keep the repo's `// given`, `// when`, `// then`, `// when / then` test markers
- leave existing Flyway migrations alone (editing one changes its checksum)

## Cleanup pass

When asked to review or clean up comments: list every comment in scope (e.g. added lines of `git diff <merge-base>`), apply the test above to each, then delete or shorten. Done = every listed comment either deleted or a one-line why for something unusual. Verify claims against the code before rewording, and run the formatter (spotless, prettier) afterwards, it can re-wrap comment lines.
