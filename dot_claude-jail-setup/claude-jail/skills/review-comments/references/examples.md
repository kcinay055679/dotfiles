# Review comment samples

Verbatim rewrites by the user (MON-195, sensor detail endpoint, 2026-10-08). Each pair is the generated draft and what the user actually wrote. Read for cadence, not content. Typos and factual slips were corrected afterwards (with the user's ok), the cadence is untouched.

The prefix tags are left off here, the user types them via espanso. The skill only adds them when the user asks for prefixes (SKILL.md rule 2).

---

#### bug, asks if intended
- draft: "this throws a 422 `object.deleted` form error, `getSensor` (line 112) throws `ObjectNotFoundException` -> 404 `object.not-found`, which is the one that keeps hidden and missing indistinguishable (BR4.11). so an unknown or rls-hidden sensor answers differently on `/{id}` and `/detail/{id}`, ... shouldn't this be `ObjectNotFoundException(Sensor.class)` too?"
- user: "this throws an objectBusinessValidation which results in a 422 with object.deleted, is this intended? Why not ObjectNotFound?"

#### convention question
- draft: "`domain.*` here, `outbound.*` in `SensorController.java:16` and ... looks like the ide collapsed the explicit imports, could we keep them explicit so the diff only shows the feature?"
- user: "do we allow collapsed imports in this project?"

#### api design
- draft: "the rest of the api is resource first (...), would `/{id}/detail` fit better than `/detail/{id}`?"
- user: "this does not seem restful, why not simply `/{id}` ?"
- adjusted with the user (since `/{id}` exists): "this does not seem restful, `/{id}` is already used for the edit dialog, why not `/{id}/detail` ?"

#### nits as statements
- draft: "could this be `rows.stream().filter(...).map(...).toList()`? that's how `MeasurementQueryRepository` builds its list"
- user: "this could be a stream"
- draft: "`start` / `end` are `NOT NULL` since V7, `hasPeriod` is always true when there is an experiment"
- user: "start and end are not null (V7__alter_experiments_columns.sql) so this is always true"

#### accepted as generated (already in the user's style)
- "type_id, unit and the alarm limits are not null (V9__split_sensor_into_sensor_and_sensor_parameter.sql), why the null checks?"
- "a sensor without parameters, a parameter without readings and a sensor hidden by rls are not tested, i think those should be covered (also the not found case in `SensorControllerTest`)"

#### duplication, proposes the alternative
- draft: "this is a copy of `SensorParameterResponseDto` plus the reading, why not reuse it?"
- user: "this is a copy of `SensorParameterResponseDto` why not a new wrapper class that reuses the existing class instead of duplicating it"
- draft: "this is the same as `SensorResponseDto`, do we need a second one?"
- user: "this looks very similar to `SensorResponseDto` i think you can generalize/simplify this. Maybe you can use sealed classes "

#### naming
- draft: "why not `latestReading`?"
- user: "`latestParameterReadingValue` would be more descriptive"

#### dead / redundant fields
- draft: "`statusCode` is always null and `parameter` is the same as the `dasParameterAlias` of the parameter, why are they in the dto?"
- user: "`statusCode` is always null (JooqSensorDetailQueryRepository.java:178) why is it on the dto at all? And do we really need to duplicate parameter since it's always on `SensorDetailParameterResponseDto` anyways"

#### drift from existing types
- draft: "`MeasurementResponseDto` uses `OffsetDateTime` and `MeasurementStatus` for the same values, i think you can reuse those instead of `Instant` and a string"
- user: "MeasurementResponseDto uses `OffsetDateTime` and `MeasurementStatus` for status and timestamp, why did you choose your own Types?"

#### junk
- draft: "this is unrelated to the ticket"
- user: "What's that? => Remove it"

#### tests
- draft: "the data is seeded, why `LocalDate.now()` and `>= 1`? => use a fixed date and the exact count"
- user: "the data is seeded so no need for `LocalDate.now()`, instead use a fixed date. Also don't compare the parameter using >=1 since you know exactly how many parameters we expect "
- draft: "why did you mock a record? you can just create one like in `SensorControllerTest`"
- user: "Why do you mock the `SensorDetailResponseDto` here? Cause in `SensorControllerTest.java:640` you simply instantiated a new one, why the drift? Do we have project conventions for this?"

#### dropped by the user
- a layering remark (controller calls one query repo directly, the other via the service, "oddball solution"): defensible either way, not worth a comment
- an unverified performance suspicion (fdw `LIMIT 1` pushdown, "did you check the plan"): not posted without proof

---

## what changed between the confirmed draft and what the user submitted

the user submitted the review as "request changes" after editing in the github ui.

#### trimmed
- confirmed: "this does not seem restful, `/{id}` is already used for the edit dialog, why not `/{id}/detail` ?"
- submitted: "this does not seem restful, since `/{id}` is already used, why not `/{id}/detail` ?"

#### added by the user (none of these were in the generated review)
- `JooqSensorDetailQueryRepository.java:154` (the nested ternaries in `toParameter`): "this looks crazy, pls simplify that"
- `JooqSensorDetailQueryRepository.java:119` (`toExperiment` rebuilding `ExperimentResponseDto` + status by hand): "why do we have this method in here? Don't we need this somewhere else too?"
- `SensorWebMapper.java:12` (wildcard import, already asked about on `SensorService.java:9`): "revert this"

the user typed these without prefix tags, and the skill leaves them off too unless the user asks for prefixes.
