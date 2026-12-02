---
name: dataflow-review
description: Plan or review a feature's architecture: who owns which concern and how data flows from the trigger through the coordinator to its collaborators. Use when planning a feature before code exists, when asked who owns what or whether a detail of the data flow is missing, and from steered-review to judge whether a change fits its intent.
---

# Dataflow review

Settle with the user one **component map** for the feature: every **trigger** (job, endpoint, listener), the **runner** that owns the conditions a run needs, the **coordinator** that orders the work, and the **collaborators** it delegates to (clients, storage, repositories). Each concern has exactly one **owner**; a component that knows a concern it doesn't own is a misfit. Run the steps in order, each ends on its completion criterion.

`java-class-style` owns how one class and its methods look. This skill stays at the level of components: which one knows what, and what crosses between them.

## 1. facts

Map what exists before asking anything: for a review the code, for a plan the ticket and the code the feature builds on. Look up the facts yourself, in the sibling repos too (infra, k8s, gitops), and dispatch a sub-agent for wide searches. Show the map as an arrow chain, one line per hop, each component with the concerns it owns today:

```
POST /sync -> Controller -> Runner (lock, thread, system user, enabled) -> SyncService (rows, removals, deadline) -> ImportService (download -> storage -> row)
```

When steered-review calls this skill, its confirmed intent statement is the goal every branch below is judged against.

Done when: every trigger, runner, coordinator and collaborator of the feature is on the map with the concerns it owns, and the facts each later branch needs are looked up.

## 2. grilling

Load the `grilling` skill and walk the design tree with the user, putting the facts from step 1 above the first round. Every branch below is visited, each with your recommended answer:

- **fit**: does the main idea serve the goal, does it hold under the constraints (prod, several replicas, restarts, packaged jar), does it reuse what exists or build a parallel solution, what is missing for the goal. A misfit is an approach-level finding, ranked above every other one.
- **owners**: trigger -> runner -> coordinator -> collaborators. Lock, schedule, background thread, security context and feature flag belong to the runner, the coordinator only orders the work, collaborators don't know each other. _MON-228: the sync service held the lock, the thread and `@Scheduled`; split into job, runner and sync service._
- **signatures**: data crosses components as arguments and results, values that travel together become a record. _MON-228: `download()` returns `FulcrumAttachmentDownload(content, sizeBytes)`, the import service hands it to storage._
- **boundaries**: stream or file, who closes what, who knows the size, which answers from an external system are trusted and which are checked. _MON-228: the size comes from the checked `Content-Length`, never from Fulcrum's `file_size`._
- **partial state**: what a failure in the middle leaves behind, the order of writes (storage before the row), what the next run repairs, what is counted per item instead of failing the whole run. _MON-228: no transaction around the sync, every step converges on what Fulcrum returns._
- **config**: validated at startup in the properties, an optional integration gets one `enabled` flag checked by its runner with one dedicated exception. _MON-228: `requireEnabled()` scattered over callers, replaced by one check in the runner._
- **readers**: every metric, event, log line and stored timestamp has someone who reads it, checked in the sibling repos. _MON-228: Micrometer counters with no exporter and no scraping, removed._

A branch the user leaves open is an **open point**: it goes into the result of step 3, for a review as a question to the author.

Done when: every branch above has a decision the user confirmed or is listed as an open point.

## 3. result

Write the agreed component map as a short section: the arrow chain from step 1 as it should be, each component with its owned concerns, the decisions per branch in one line each, the open points. When the work has an AI-DLC intent, put it in that intent's record next to its design artifacts; otherwise show it in the chat.

Done when: the section exists and the user confirmed it matches what was agreed.
