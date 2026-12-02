---
name: java-class-style
description: The user's conventions for writing Java (Spring Boot, jOOQ, MapStruct): clear data flows based on the codesmells.org catalog, one job per method, names that say what a method does, Optional instead of null, Spring wiring, startup validation, jOOQ mapping, dependency choice. Use when writing, refactoring or reviewing any Java class, renaming methods or classes, or when a name or a data flow is unclear.
---

# Java class style

The test for every name is the **call site**: read `service.methodName(arg)` aloud in the caller. It has to say what happens and what comes back without opening the method.

## Data flow (codesmells.org as the base)

The smell catalog of codesmells.org is the yardstick, the full list with descriptions is in `~/.claude-jail/skills/review-codesmells/references/catalog.md` (or run the `review-codesmells` skill on the change). Before handing code over, check it at least against these, they are the ones that came up:

- **Long Method / Side Effects**: a method does one job. An orchestrating method only calls steps, each step gets its data as arguments and hands a result back. When a method downloads, converts, stores and saves, split it, often into its own class (`FulcrumDocumentSyncService` orchestrates, `FulcrumDocumentImportService` imports one document).
- **Tramp Data / Data Clump**: values that always travel together become a small record (`ImportCounts(imported, skipped, failed, outOfTime)`), values a method only passes on should not be its parameters.
- **Speculative Generality / Lazy Element**: model what the user cares about, not every shape the source system has. When the user sees one thing (a Fulcrum Document with its metadata and its file), it is one domain type; split off only a part that really lives on its own (the `file`, which storage and sync handle separately). No entry/citation/details layers "for clarity".
- **Null Check / Afraid To Fail**: a method that may find nothing returns `Optional`, never `null`. Swallowing an error happens in exactly one place and the method says so (`…Quietly`).
- **Hidden Dependencies**: configuration is checked once when the context starts, not by every caller (see Spring below).
- **Uncommunicative Name / Fallacious Method Name / Inconsistent Names**: see naming.

Data flows in one direction and is visible in the signatures: input -> transform -> result. No method reaches into a field to find what it should work on when the caller could hand it over.

## Naming

- **Name by meaning, not by mechanism.** A name says what a result means for the caller, in the domain's vocabulary (the words the UI and `CONTEXT.md` use), not how it is obtained. `isHeld(lockName)` (ShedLock) is `isSyncRunning()`, `findLastSeenAt()` (a column) is `findLastSuccessfulSyncAt()`, `saveSeen` is `saveSynced`. Mechanism words (held, seen, flag, row, record, lock) belong inside the implementation; a column follows the domain word too (`last_synced_at`).
- **Name a method by what it does, never by who calls it or when.** `syncOnSchedule()` names the scheduler, `syncUnlessRunning()` names the behaviour. Same for `handle…FromController`, `…ForJob` and friends.
- **Name a permission check by the rule it checks, not by the action it guards.** `canUploadDocumentsTo(sensorId)` / `requireUploadAllowed` hide the rule; `canWriteAnExperimentOf(sensorId)` / `requireWritableExperimentOf(sensorId)` say it (the caller may write one of the sensor's experiments). Same for the SQL function behind it (`can_write_an_experiment_of_sensor`, next to `can_write_experiment`, `can_access_sensor`). A flag sent to the UI may keep the action name (`canUploadDocuments`): there the action is what the consumer needs.
- **Name a class by its job.** `FulcrumAttachments` says nothing, `FulcrumAttachmentDownloadClient` says it downloads attachments from Fulcrum. No vague parts like `Details`, `Info`, `Data`, `Manager`: a part that deserves its own type gets the domain word (`FulcrumDocumentFile`), and that word goes into `CONTEXT.md`. Often the better fix for a vague part is to drop it (see Speculative Generality).
- **A class annotated `@Service` ends in `Service`** (`FulcrumDocumentImportService`, not `FulcrumDocumentCopier`). Clients end in `Client`, mappers in `Mapper`, repositories in `Repository`.
- **Name the return value, not the input.** A method that takes `List<StoredOwners>` and returns experiment IDs is `idsOfExperimentsWithOwners`, not `experimentsWithOwners`.
- **`…Of(x)`** for something derived from the argument: `formerOwnersOf(experiment)`, `storedOwnersOf(experiment)`, `resolveOwnersOf(experiments)`.
- **`find…`** when the method asks an external system or a repository: `findWriteGroupsOf(experimentId)` asks Keycloak, `writeGroupsOf` would hide that.
- **`…By<Key>`** when it returns a map: `visibleOwnersByExperiment`, `pisByExperiment`, `ownersByExperimentForExport`.
- **A verb for what really happens.** `resolveOwnersOf` (IDs resolved against Keycloak) beats a bare `withOwners`, which only says something gets attached.
- **Say what the signature can't show**: `startSyncInBackground()` (returns before the work is done), `syncAndRelease(lock)`, `…OrFail` throws, `…Quietly` logs and swallows, `reject…` validates and throws, `drop…`/`remove…` writes, `require…` throws when a precondition is not met.
- **A method that serves one consumer names that consumer exactly**: `ownerColumnFilterValues` (which filter, and that these are its values), not `filterableOwners`.
- **Overloads share a name only when they do the same thing at a different cardinality** (one / `List` / `PagedResult`). Two private helpers with different shapes get different names.
- **Grammatical and without filler**: `rejectOwnersWhoAreNotPis`, `ownersAmong` instead of `onlyOwnersAmong`.
- **One meaning per word inside a module.** When a domain term already means something else nearby, define it in `CONTEXT.md` / an ADR or pick another word.

## Effects visible at the call site

- **One method, one effect.** A method that both decides and writes gets split: the decision becomes a pure function, the write a `void` method, so the call site reads what happens:
  ```java
  List<UUID> noLongerInFulcrum = idsNoLongerInFulcrum(storedById, fromFulcrum); // pure
  documentRepository.markRemovedFromFulcrum(noLongerInFulcrum);                 // only writes
  ```
  instead of `int removed = repository.markRemovedUnlessSeenAt(seenAt)`, which hides the rule in SQL.
- **Decide with the data you already have.** When the caller already holds what the decision needs, decide in Java instead of asking the database again.
- **No return value as a by-product.** A write does not return a count (or the saved thing) just so the caller can log it; the caller derives what it needs from its own data (`noLongerInFulcrum.size()`).

## Null and Optional

- A method that may have no result returns `Optional<T>`. It never returns `null`.
- Record components and parameters stay plain types, a nullable one gets jspecify `@Nullable` (no `Optional` fields or parameters). Where callers need it, add an accessor that returns `Optional` (`removedFromFulcrumAt()` next to the `@Nullable removedAt` component).
- When a framework answers `null` (a response body, a SQL `max` over no rows), wrap it right there with `Optional.ofNullable`.

## Spring

- **A class Spring manages is a `@Component` / `@Service` / `@Repository`**, so it is visible on the class. No `@Bean` method in a `@Configuration` that just calls `new` on our own class. `@Bean` is for third-party types we can't annotate (a `LockProvider`, a configurer).
- **Spring-native first.** Before writing infrastructure check whether Spring/Boot already ships it (HTTP service groups via `@ImportHttpServices` instead of a hand-built `HttpServiceProxyFactory`, `RestClient.Builder` injection, `@ConfigurationProperties` records). A new dependency needs a reason written down (ADR alternatives): what Spring offers, what the alternatives cost, why this one.
- **Validate configuration at startup**, in the `@ConfigurationProperties` record (compact constructor or `@Validated`), never in the callers. An optional integration gets an explicit `enabled` flag; while it is on, its required values are checked at startup, while it is off every call throws one dedicated exception (`FulcrumDisabledException`) that `GlobalErrorControllerAdvice` maps once.
- A component that builds its own `RestClient` from the injected `RestClient.Builder` is tested against a local `HttpServer`, `MockRestServiceServer` would be replaced by its request factory.

## Persistence (jOOQ)

- **Mapping jOOQ record -> domain lives in a MapStruct mapper next to the repository** (`<Aggregate>JooqMapper`, `@Mapper(componentModel = "spring")`, injected, used as `fetch(mapper::toEntry)`), like `OrganisationJooqMapper`. Never `private static toDomain` methods inside the repository. Nested domain parts are separate mapper methods mapped from `"."`; conversions MapStruct can't infer get a small `default` method (`keywordsOf(String[])`).
- Read flow (query repositories -> ReadDto) projects with `Records.mapping(Dto::new)`, no MapStruct (ArchUnit enforces it).

## Structuring a class

In this order:

1. public constants, then the logger
2. fields, then the constructor
3. one block per use case: the public methods first, then their private helpers in the order they are first called, so the class reads top-down
4. generic static utilities at the very bottom, private records last

Keep services stateless. Make helpers `private static` when they use no field. Prefer a `switch` over a sealed type and a short `orElseGet` chain over nested `if`s.

## When renaming

- Rename every caller, test stub and test method name in the same change (a test named after the old method is a stale name too).
- When a name was asked about, offer two or three candidates with their call sites and a recommendation before applying one.
