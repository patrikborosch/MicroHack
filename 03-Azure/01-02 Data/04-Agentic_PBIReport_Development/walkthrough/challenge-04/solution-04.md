# Walkthrough 4 - From exploration to specification

[Home](../README.md) | [Previous](../challenge-03/solution-03.md)

## Coach brief - make hidden assumptions visible

Read [the participant challenge](../../challenges/challenge-04.md). The solution is
a reviewable agreement and a demonstrably independent rebuild, not a longer prompt
or a copy of the original report. Let participants write their own specification.
Keep the reference agreement below coach-only; do not hand it over as a template
before they have reasoned through the task.

There are two human checkpoints: approve the specification before the rebuild,
then approve the evidence and reflection before the debrief. Creating the second
workspace comes first, as the challenge requests; further build work waits for
specification approval.

| Ask the participant | Listen for / next coaching move |
| --- | --- |
| What did your first conversation know that a fresh one would not? | Explicit scenario, input versions, business definitions, resource boundaries and chosen approach rather than "do the same again." |
| What must happen first, and what proves the next step is safe? | Ordered dependencies with measurable checks, not just a task list. |
| Could an item exist and still fail this gate? | Content, correctness and behavior checks rather than existence-only success. |
| Which decisions can the agent verify, and which belong to a person? | Recorded human approvals and honest unverified results, not agent self-approval. |
| How will you prove this report does not quietly use the first solution? | Actual data/model/report bindings and query evidence, not matching names or screenshots. |
| What should happen after a failed check or an interrupted run? | Stop/report/review behavior and bounded verification/reuse, not blind recreation. |

Begin with "Which missing sentence would most likely make the agent guess?"
If needed, ask the learner to take one vague requirement and identify an expected
result, check and evidence. Only if they remain blocked, work through one gate
together; ask them to design the next one themselves. A plain-language specification
is valid if it is precise. Do not require code, a special spec format or a framework.

## Coach-only reference solution - prepare the agreement

After Challenge 3 approval, have the learner use Copilot to propose and create a
second, distinct workspace on the supplied shared F16 capacity. Read back its
actual identity and assignment; preserve the first workspace and its artifacts.
No new capacity, cross-participant access or capacity-admin grant is needed.
If permissions block this, escalate to the organizer rather than changing scope.

A satisfactory saved specification makes the following decisions explicit:

| Area | Reference content to look for |
| --- | --- |
| Business outcome | Recreate the selected scenario's trusted data, reusable business definitions and two-page management report; identify the intended audience and decisions. |
| Inputs | Same scenario and dataset version as the first build; resolvable local references to the business brief, dictionary, manifest and report design brief. Verify source integrity before loading. |
| Boundaries | Actual second-workspace identity and allowed capacity; the first workspace is read-only for comparison, never a build dependency or write target. No other participants' resources or secrets in the specification. |
| Chosen implementation | The participant's accepted loading approach, explicit semantic-model design and reviewable report source, described sufficiently to reproduce without the earlier conversation. |
| Sequence | Verify inputs and target; create Lakehouse and load tables; verify data; create and verify the semantic model; create and verify the report; compare results; exercise a safe completed-stage retry. |
| Approval contract | Review the plan before writes; stop at named human gates. Human approvals are explicit records, never inferred from silence or manufactured by Copilot. |
| Failure contract | Record expected versus actual and stop dependent work on FAIL or unverifiable results; request help for missing access or capability. Do not substitute zeros, change expected values or silently change approach to obtain a pass. |
| Retry contract | Resolve saved IDs, inspect current state and reuse verified resources. Stop on ambiguous ownership, conflicting items or uncertain writes; do not blindly repeat create operations or delete/rebuild everything. |
| Evidence and versions | Saved agreed specification, any amendments, actual resource bindings, query text/selections/results, report checks and human approvals, all stored privately without credentials. |

Ask the participant to have Copilot review this agreement for ambiguity without
executing it. Reference materials must actually be available to the fresh
conversation: a reference to an inaccessible portal link is not enough. Use the
staged local files where appropriate without treating that as a fix to portal links.

## Reference quality gates

These are coach comparison criteria, not mandatory participant gate names.
Use expected values from the reviewed scenario manifest and brief; do not invent
numeric baselines or accept the first build as the only oracle.

| Gate | Expected result and evidence | Continue only when |
| --- | --- | --- |
| Target and inputs | Saved second-workspace/capacity IDs match read-back; selected package integrity/version checks pass; references are readable. | The target is unambiguous and inputs are verified. |
| Lakehouse tables | All eight expected tables have appropriate types, valid keys/relationships and exact reference counts; independently rounded CHF controls match. Preserve evidence of complete loading. | All required data checks pass; otherwise no dependent model build. |
| Business model | Binding uses the second Lakehouse's tables; at least six brief-defined figures reconcile with independent controls. Check 2024/2025, one/multiple months, leap-year February, missing comparator, no-data and unsupported scopes. | Checks pass and unavailable/invalid results are explicitly blank/explained as required. |
| Report | Two populated pages use the second semantic model, contain meaningful labels/status and synthetic notice, and reconcile with verified queries under the same selections. Inspect actual rendering, filters and reset. | Executable checks pass and a person records the required visual/interaction review. |
| Comparison | Both builds agree on expected counts/figures and required behavior under equivalent selections; each also agrees with independent controls. Layout or item IDs need not be identical. | Any difference is explained and resolved against the specification, not concealed by copying the old result. |
| Retry | Re-executing a completed stage resolves/reuses the intended items, creates no unintended duplicates and preserves expected counts/totals and bindings. Compare before/after inventory and checks. | Evidence demonstrates safe reuse, not just a second success message. |

The specification should identify any additional human approval points and what
evidence they require. Distinguish machine-checkable results from judgment about
clarity, usefulness and acceptable tradeoffs. An agent may assemble the evidence,
but cannot mark a human gate approved.

## Human checkpoint 1 - approve the specification

Ask the participant to explain one dependency, one measurable gate, one failure
path and one retry in their own words. Ask "Could the agent satisfy your words
while producing the wrong result?" Choose a vague clause for them to improve,
rather than rewriting the whole document for them.

Approve when a fresh conversation can resolve the inputs and destination, follow
the chosen sequence, distinguish passes from unknowns and stop for human decisions.
Record approval against the saved version. If not ready, agree the smallest
clarification and review again; do not allow the rebuild to start merely because
Copilot says the specification is complete.

## Execute in a fresh conversation

The participant supplies only the agreed specification and its referenced
materials, including the actual second workspace. The earlier chat must not be a
hidden prerequisite. Ask for a plan first and review it against the agreement
before allowing writes.

Execute and verify one stage at a time. The technical reference routes in
Walkthroughs 1-3 can help coaches diagnose a blocker, but must be rebound to the
second workspace's actual items. Never reuse the first workspace's IDs, source
URLs or report connection as a shortcut. Keep required authentication outside
the specification.

If a requirement changes, pause dependent work, save an amendment with its reason,
review the revised plan and obtain human approval where the agreed gate is affected.
Preserve the previous version and failed evidence. Do not retroactively label the
original execution as compliant with words added afterward.

## Prove independence, compare and retry

Inspect the rebuilt model's actual table locations/source expressions and the
deployed report's semantic-model binding. They must resolve to the second
workspace's own Lakehouse and model, with no shortcuts or other build dependencies
on the first. Query the second model and open its actual deployed report.
Matching display names, a copied screenshot or a link to the original is insufficient.

Compare both builds using identical date/product/scope selections and independent
reference controls. For banking, check stock as-of dates versus transaction flows;
for insurance, verify complete-month periods, signed reserve movements and
claim-type scope. Ask "If both builds share the same bug, which independent check
would expose it?"

Use a completed stage for the required retry. Record item IDs/inventory and
counts/totals before and after; verify correct reuse and no unintended duplicates.
Do not delete the first workspace, revoke access or deliberately corrupt data to
prove independence or simulate a failure. Discuss the specified failure response
without requiring an additional destructive experiment.

## Human checkpoint 2 - approve the debrief

Ask the participant to show the agreed versions, execution plan, rebuilt artifacts,
gate outcomes, dependency checks, comparison and retry evidence. Then ask:

- What did the specification make explicit that your first chat had left implicit?
- Where did it prevent a wrong decision, and where did a person still need to judge?
- What happened on retry, and what would stop the agent after a failed gate?
- Which improvement would make this agreement easier for a colleague to follow?

Approve when the learner can explain those decisions and support the repeatable,
independent build with evidence. A genuine discovered ambiguity is a learning
result, not something to hide; require a reviewed amendment and appropriate recheck.
Record final approval privately and direct the learner to the
[finish and debrief](../../challenges/finish.md). Organizers retain cleanup ownership.

This is a new editorial reference walkthrough, not a live execution record.
Track specification/rebuild evidence under AC-13 and related release gates.
