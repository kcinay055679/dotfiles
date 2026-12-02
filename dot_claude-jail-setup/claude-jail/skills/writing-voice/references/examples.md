# Voice samples

Verbatim text written by the user, or written for the user and accepted. Read for cadence, not for content.

---

## Sample 1 - a refactoring ticket the user wrote themselves

Note: nested `####` per concern, imperative work items, lowercase headers, no bold, no em dashes, typos left in.

```markdown
### refactor and clean up form modal 
#### model-actions
the entire modal-actions component needs a refactoring:
there should be seperate components:
PctsPrimaryButtonComponent
PctsSecondaryButtonComponent
PctsWarnButtonComponent
PctsFormSubmitButtonComponent

#### simplify modalForm
create a modalFormHelper using composition
the helper should be provided in the builder as part of the newly created injector

the helper should collect the following functionality:
- on cancel
- on delete
- onSubmit
also the condition to show the delete button should be a boolean inside the builder 

## simplify base-form
- create new component model-form-title
- base-form-actions should be removed and aligned with the `pcts*ButtonComponent` components  

#### the entire forms should be rewritten using signal forms
- this requires a rather larger refactoring of the pcts-form-field inclluding the error handling and label translation


#### refactor modal e2e tests
- create a generic e2e testfile that tests the common add/edit functionality includidingn close, submit with the different submodes and delete 


#### forntend auth guard 
- add validation methods as consts and pass them to the auth guard
```

---

## Sample 2 - a technical analysis the user wrote themselves (csp / nonce flow)

Note: reasoning in public, `~~strikethrough~~` instead of deleting a wrong conclusion, blockquote plus italic attribution, `=>` proposal list, sources linked inline, opinions marked as opinions.

```markdown
since @peggimann asked me to take a look at it and everything related to the csp and it's optimal definition on cloudfront i analyzed this pr and everything related to the csp.

First of all `inlineCritical` is an angular optimization feature that allows anglar to analyze the application at compile time and puts the critical css (css that will significantly improve the [FCP](https://web.dev/articles/fcp)) the downside is of course that the CSP has to be less strict since inline-css has to be allowed. In my opinion we can ignore the permormance loss at the moment since the gains are much higher. 

https://0xdbe.github.io/AngularSecurity-DisableInlineCriticalCSS/

About the nonce flow in angular with cloudfront ([Angular docs](https://angular.dev/best-practices/security#content-security-policy)) 
~~Since we serve our assets (css files and similar) from a different domain than the rest of the angular application `self` will not be enough and we have to use a nonce flow.~~ 
Since angular is required to use inline css we have to use a nonce flow (see the [commit](https://github.com/angular/angular/commit/17e9862653758ebdbd29771cd4ec8a59436497d6) description and the angular docs), additionally i would advise to set the remote url we load our assets from, to to cover our assets files too 

so i would propose we use the following
- inline scripts / inline styles => nonce flow
- scripts loaded in index.html => autocsp +  strict-dynamic (or the nonce flow, since we need it anyways)  
- styling files loaded in index.html => nonce flow

The meta tag is considered secure because of the following reasons:
- once the index.html is fetched any changes to the meta tag are ignored as the csp from the meta tag is only read right after the fetch, this also means that any xss attack would be ignored 
- Since Angular puts the meta tag at the beginning, the risk that things can be fetched before the csp is applied is none existent
- Any additional csp config (ex. additional csp set on cloudfront) can only tighten the csp and never loose it
```

---

## Sample 3 - puzzle/pcts#905, rewritten in this voice and accepted

```markdown
## Description

#377 needs three nearly identical editable tables (degrees, experiences, certificates): a name column, n selection columns, the resulting points per row and a total row.

`GenericTableComponent` is display only at the moment, a cell renders a string through `GenCol.getValue` + the formatter pipes, there is no form state, no row expansion and no footer/total. building that three times per calculation page, and again for whatever table comes next, is the thing we want to avoid.

## Possible Approaches

- extend `GenericTableComponent` with an optional form mode
- a separate component that reuses `GenericTableDataSource` and the column template directives
- composition: keep the display table as it is and add the form cells purely through consumer provided column templates

the implications of each should be investigated and validated with a peer before implementing.

## Possible Culprits

#### the selection semantics are not the same per table
degrees are checkboxes (several relevancies at once), experiences and certificates are radios (exactly one). same component, configurable per column group, hardcoding one of them and retrofitting the other later is going to hurt.

#### the certificate columns are not relevancies
their headers are point buckets (2 / 1.5 / 1 / 0.5 / 0), so the column set is data driven and a fixed three relevancy component does not cover it.

#### expansion row vs the existing `mat-table` rows
the expanded editor (comment field + one weight input per selection column) is a second `<tr>` per entry and the table already owns `matRowDef` / `matHeaderRowDef` and the sticky header. has to be checked against the "show all / show less" toggle too, since that one filters by *index* (`withLimit(10)`).

#### the weights are percent, not fractions
the wireframe shows `0.8` / `0.2`, the agreed contract is percent summing up to 100, so don't copy the wireframe literally.

#### one checkbox = weight 100
a single selected checkbox is implicitly weighted and the user never types a number, two or more start at 0/0/0 and have to be filled. we have to decide where the implicit weight gets materialized (on toggle or only on save), inconsistent answers here produce entries that look valid and save invalid.

#### the rest
- the sum validation runs live *and* on save (agreed), the live state can legitimately be invalid while editing, so an invalid row has to be blockable without wiping what the user typed
- `createSortingAccessor` sorts on the displayed values, sorting mid edit reorders the rows under the user and must not detach the form state from its row
- the column headers currently go through `camelToSnake` + `scopedTranslation`, data driven headers like `1.5` have no key, so we have to decide what a non translatable header does

## Acceptance Criteria

- [ ] a table can be configured with a name column, n selection columns and a points column, from a column definition
- [ ] the selection column group is configurable as single select or multi select
- [ ] a row is expandable, the expansion offers a comment and one weight input per selection column
- [ ] a single selection needs no manual weight, multiple selections require weights summing up to 100
- [ ] an invalid weight sum is visible while editing and blocks saving
- [ ] the header row shows the total of the points column
- [ ] the existing read only usages (cv tables, calculation overview) keep working unchanged
- [ ] shows max 10 entries with a toggle for the rest, the toggle is still correct in form mode
- [ ] Unit tests
- [ ] E2E test covering select -> expand -> weight -> save
- [ ] All DoD items are OK (check the whiteboard)

## Depends

- #904

## Additional Information

- https://github.com/puzzle/pcts/issues/377
- [Wireframe](https://files.puzzle.ch/apps/collectives/BBT-Java-24/UI-8184747) (auth-gated, returns 401 unauthenticated)
```

---

## Sample 4 - puzzle/pcts#914, Strategy and Possible Culprits sections written in this voice and accepted

```markdown
## Description
To cover the functionality required by the certificate master we need to extend the generic table so a row can be expandable

<img width="1380" height="1203" alt="Image" src="https://github.com/user-attachments/assets/cda5ba2f-d902-4760-9816-b5eead6d5852" />

## Acceptance Criteria
- [ ] The content of the expandable row is definable from outside using a mechanism like ng-content
- [ ] All DoD items are OK (check the whiteboard)



## Additional Information
-

## Strategy

plain `<ng-content>` does not work here, the content gets projected exactly once and has no per row context. so we do the same thing the table already does for the custom cell templates: an `ng-template` in the content plus a directive that captures the `TemplateRef`, and the table renders it with `ngTemplateOutlet` and `context: { $implicit: entity }`.

#### the directive
- new `RowDetailTemplateDirective` (`ng-template[appRowDetail]`) next to `ColumnTemplateDirective`
- it has a `static ngTemplateContextGuard` like the existing `TypedTemplateDirective` so `let-entity` stays typed, the (optional) input value is only there to infer `T` (`[appRowDetail]="dataSource"`)

#### opt in
- the feature is enabled by the presence of the template, not by a boolean input: `isRowExpansionEnabled = computed(() => !!this.rowDetailTemplate())`
- no template => the table renders exactly as before, so no migration for the existing tables

## Possible culprits

- **content projection through a wrapper**: see above, this silently does nothing, the table just renders without a toggle column. worth a test whenever a new wrapper is added
- **`matCellDef` context**: with `multiTemplateDataRows` the row index is exposed as `dataIndex` instead of `index`. nothing uses it right now, but anything added later will silently get `undefined`
- **the row click**: rows already emit `entrySelected` (opens the edit dialog / detail link), the toggle has to `stopPropagation()` or every expand opens a modal
```
