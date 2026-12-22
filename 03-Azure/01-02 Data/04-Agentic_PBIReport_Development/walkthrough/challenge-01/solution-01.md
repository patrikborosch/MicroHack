# Walkthrough 1 - From CSV to a trusted Lakehouse

[Home](../README.md) | [Next](../challenge-02/solution-02.md)

## Coach brief - discover before implementing

Read [the participant challenge](../../challenges/challenge-01.md). The outcome is
trusted Delta tables and an informed participant, not a particular loading tool.
Keep this guidance coach-only. Do not start by naming the
landing location or listing ingestion tools for the learner.

| Ask the participant | Listen for / next coaching move |
| --- | --- |
| What does one row represent, and what should arrive in Fabric? | Their own explanation of the chosen scenario, expected files and row meaning; ask them to locate a supporting definition in the dictionary. |
| Where could you keep the originals in your Lakehouse, and why there? | A distinction between source files and queryable tables. If stuck, ask what they can discover by exploring Lakehouse documentation with Copilot. |
| What could turn these files into tables, and what made you choose that approach? | A documented, permitted method and understandable tradeoffs, not a memorized tool name. Ask which requirement their choice satisfies. |
| If every amount became text, which check would expose it? | Suitable types, not just visible table names. Ask them to inspect an actual schema and one amount/date. |
| How would you notice a missing file, broken relationship or duplicated second load? | Independent file, key, count and financial checks, including a real rerun. Ask to see results rather than "Copilot said it worked." |

For a learner needing a hint, first ask which manifest or dictionary entry could
answer the question. Next suggest asking Copilot to explain that entry using one
row. Only with further help needed, walk through one check together; let the
participant apply it to the remaining tables. Do not reveal Challenge 2's artifact.

## Readiness and workspace

This is a source-based example, **not new live-test evidence**.
Verify host/license/model/policy readiness first. Ask Copilot to propose each
operation and show its target; review before execution. Manual portal experiments
are allowed within the same permissions.
Participants connect to the VM first, choose their Copilot tool and check Fabric
skills as described in host readiness; do not reintroduce manual version checks
or an initialization script as participant prerequisites.

At Challenge 1 start, have Copilot create a workspace using the supported Fabric
workspace API, resolve its returned ID, then assign the organizer-provided F16
with the documented `assignToCapacity` operation. The administrator must have
preflighted tenant workspace creation and capacity-assignment rights. Shared
deployment grants participants capacity Admin under the user-directed lab policy.
Read back workspace capacityId.
On retry, use the saved actual workspace ID; stop on ambiguous name-only matches.
The creator administers **their workspace**. Although the lab also grants capacity
Admin, do not change shared compute settings or permissions during this exercise.

Create a schema-enabled Lakehouse (`Lakehouse` type), inspect the actual `dbo`
table namespace and managed SQL analytics endpoint, and record its ID privately.
Do not claim item-type enforcement from a workspace role or these instructions.
If the managed endpoint is blocked by policy, escalate; do not disable policy.

## Verify the inputs and let the participant choose

Use the staged dataset validation described in host readiness. Ask which manifest
entries identify the selected scenario and how the participant will verify all
expected files arrived intact in their chosen Lakehouse location. Do not prescribe
a folder layout, upload executable verifier code or require tool-specific metadata
as part of the learner's solution.

Ask "Which Fabric capabilities could meet your requirements, and what would you
compare before choosing?" Let the participant research with Copilot, explain
tradeoffs and propose a plan. Do not introduce a preferred tool or list of options
before the learner explores.

If they need a more concrete hint after exploring, suggest comparing **Notebooks**
and **Dataflows Gen2** with Copilot:

| Approach | Questions to help the participant compare |
| --- | --- |
| Notebook | Would a code-based approach help you express and review the transformations and checks? How would you understand the generated code, execute it and control repeat runs? |
| Dataflow Gen2 | Would a Power Query-based approach help you understand the transformation steps? How would Copilot help create and inspect the definition, configure the Lakehouse destination and verify refresh/write behavior? |

Neither is the required answer, and these are not the only possible methods.
Ask "Which better fits your experience and this task, and what evidence supports
your choice?" Both must produce the required Delta tables and pass the same
integrity, correctness and rerun checks. Verify the chosen approach's support in
the event environment and available Copilot skills before proceeding; do not
assume equivalent automation capabilities. No code example is needed for this
coaching discussion.

Review the chosen method's actual source, destination, column mappings, data types
and write behavior before approving execution. Ask "What will happen to existing
rows when you run this again?" The participant should understand their choice,
not merely accept a generated default.

If their method requires permissions or item types not currently available,
escalate to the organizer. Do not steer them to another tool merely to hide a
configuration limitation, and do not bypass controls. Record the blocker and
agree a permitted way forward before proceeding.

Check the actual execution outcome and resulting tables, not only that an item
was created or a request accepted. When an operation is asynchronous, wait for
its terminal result with bounded polling and inspect any errors.

## Reconcile twice and recover deliberately

Ask the participant to inspect the actual persisted Delta tables: expected table
set, schema, keys, related records, row counts and financial controls. Compare with
the trusted manifest and dictionary independently of the loading logic. Use exact
counts and CHF totals rounded independently to two decimals.

Have them run their chosen load again and compare before/after results. Require
unchanged expected counts and totals, no duplicate rows and no unintended duplicate
items. Do not mandate a particular implementation of safe loading; ask how their
chosen write behavior achieves that result.

Ask "If execution stopped halfway through, how would you discover what completed
and decide what to rerun?" Expect explicit verification and a deliberate recovery
plan, not blind recreation or deletion. Stop on ambiguous targets or conflicting
data, and review proposed corrective changes before execution. Do not demand
tool-specific completion markers or physical table naming.

Keep the chosen approach, actual resource bindings, source-integrity checks,
execution results and both reconciliation results privately. Do not approve
progression while required checks remain incomplete or failed. Record actual
method-specific pilot results for both scenarios against AC-04; this text revision
adds no runtime PASS.

## Human checkpoint - approve progression to Challenge 2

Ask the participant to show their own workspace's capacity assignment, Lakehouse,
intact originals and typed Delta tables, then explain the location and method
choices without reading generated text. Ask "Which independent result convinced
you?" and "What stayed the same after the second load?"

Approve when they can explain the decisions and demonstrate complete data,
suitable types, valid relationships and unchanged counts/totals after rerun.
Do not require code fluency, the coach helper or exact physical table naming.
If evidence is missing, ask "What is the smallest check that would settle this?"
and review that result before approving. Record approval privately; only then
direct them to Challenge 2 using the participant page's "Next..." navigation.
