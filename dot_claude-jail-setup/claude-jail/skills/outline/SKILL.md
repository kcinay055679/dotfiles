---
name: outline
description: Describe one idea from the conversation in a few German sentences plus the types and method signatures that carry it, for juniors to implement or for comparing ideas.
disable-model-invocation: true
---

Turn one idea from the conversation into an **outline**: a terse German description of the idea, backed by just enough code that the direction is clear, while the implementation stays open for the reader to write.

## Steps

1. **Pick the idea.** Use the one named in the args (`/outline B`), else the latest idea the conversation settled on. Build only from the conversation; pull in tickets, files or other sources only when the args explicitly ask for it.
2. **Settle the direction.** When the conversation leaves a design decision open that changes the code, run `mattpocock-skills:grilling` on those decisions first. Done when every name and type in the code follows from a settled decision.
3. **Write the outline** as described below.

## The outline

One ````` ````markdown ````` block (4 backticks, so inner fences survive), nothing before or after it.

Inside, in this order:

1. **Idea**: German prose in the user's voice (`writing-voice-de`), a few sentences at most, grammar sacrificed for brevity. Says where the logic lives, what goes in and out, and what happens on the way back.
2. **Code**: one fence in the project's language, with no file paths or file boundaries: finding where each piece lives is the reader's work.
   - New types and interfaces in full, with every field and its type: they carry the design.
   - Related types derive from one source of truth (the backend DTO when there is one) via `Omit` / `Pick` / `&`, so only the differing fields are spelled out. A field list moving into the source of truth collapses to `// … fields of today's <Type>`.
   - Existing types and code only as the changed lines, with the rest of the type collapsed to `// …`. Leave an existing piece out entirely when it stays as it is.
   - The methods that carry the idea, as signatures only, body written as `{ … }`.
   - **Crux** (optional): the one piece that decides the idea, implemented, at most ~10 lines. Include it only when the prose and signatures alone leave the idea ambiguous.

Comments only where they save a sentence of prose, a few words each. No tests.

## Example

`/outline B` after a discussion about normalising degree calculation DTOs in the service:

````markdown
Normalisierung im fetchenden Service machen: DTO vom Backend direkt im HTTP-Call auf normalisiertes Frontend-Model mappen, alle Relevanzen vorhanden, nicht gewählte `null`. DTO ist Source of Truth, Model davon abgeleitet. DTO verlässt Service nie. Beim Update dasselbe umgekehrt, `null` Relevanzen fallen raus.

```ts
export interface CalculationDto {
  // … fields of today's CalculationModel
  degreeCalculations: DegreeCalculationDto[];
}

export interface DegreeCalculationDto {
  id: number;
  degree: DegreeModel;
  relevancies: Partial<Record<Relevancy, number>>;
  comment: string | null;
}

export type CalculationModel = Omit<CalculationDto, 'degreeCalculations'> & {
  degreeCalculations: DegreeCalculationModel[];
};

export type DegreeCalculationModel = Omit<DegreeCalculationDto, 'relevancies'> & {
  relevancies: Record<WeightedRelevancy, number | null>; // null = not selected
};

export function toCalculationModel(dto: CalculationDto): CalculationModel { … }

export function toCalculationDto(model: CalculationModel): CalculationDto { … }

export function toDegreeCalculationModel(dto: DegreeCalculationDto): DegreeCalculationModel { … }

export function toDegreeCalculationDto(model: DegreeCalculationModel): DegreeCalculationDto { … }
```
````
