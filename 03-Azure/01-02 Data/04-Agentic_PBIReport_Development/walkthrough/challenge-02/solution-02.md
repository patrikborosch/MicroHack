# Walkthrough 2 - Engineer the business model

[Home](../README.md) | [Previous](../challenge-01/solution-01.md) | [Next](../challenge-03/solution-03.md)

## Coach brief - start with consistent answers

Read [the participant challenge](../../challenges/challenge-02.md). Do not open
with "create a semantic model" or hand over DAX. Let the learner investigate where
reusable relationships and business definitions should live; name and explain the
semantic model, Direct Lake and DAX after that discovery.

| Ask the participant | Listen for / next coaching move |
| --- | --- |
| What would go wrong if two reports defined this figure differently? | A reason for shared definitions, not merely another artifact. Ask where those definitions could be reused. |
| Which six figures matter to management, and what does each mean? | Definitions from the selected brief before formulas. Ask them to work one figure through with a small example. |
| What does one row mean on each side of this relationship? | Fact grain, unique dimension keys and filters that do not multiply amounts; no unjustified fact-to-fact join. |
| Does adding January and February balances answer the same question as adding transactions? | Stocks versus flows and an explicit as-of date. Ask which period the displayed value represents. |
| Can this filter meaningfully apply to every figure? | Awareness of nonconformed scope and a blank/status rather than a misleading total. Ask for a counterexample. |
| How could we know this deployed calculation is right without trusting its own formula? | An independent manifest control or hand-worked case compared with actual query results. |

If stuck, ask them to research reusable business definitions in Fabric/Power BI
with Copilot. Next ask for a relationship sketch and one worked figure. Only then,
if needed, explain one relationship or calculation; have them derive and check
another themselves. For experienced participants, ask for a selection that would
break a plausible but incorrect calculation.

## Prepare the model with the participant

Approve Challenge 1, including its second load and complete reconciliation.
Ask "Which tables will your shared definitions use, and how will you confirm
they are the correct ones?" Have the participant resolve the actual workspace,
Lakehouse and complete set of tables rather than rely on names or guessed bindings.
Do not require a folder, table suffix or completion marker specific to one loader.

After the learner discovers the semantic model, ask how it can use the existing
Lakehouse data without an unnecessary copy. Discuss Direct Lake and have Copilot
help them verify the supported approach in the event environment. Confirm source
access and authoring entitlement before writes. Escalate missing capabilities
rather than quietly changing the agreed design or accepting an empty model.

## Author and review the model

Ask the participant to sketch the relationships and define their selected business
figures before Copilot implements them. Review the proposed changes together:
unique dimension keys, appropriate filter direction, understandable names,
descriptions, hidden technical fields and suitable date, CHF and percentage formats.

Ask "How will a report author find the right field and understand its meaning?"
Check that dates are unique and contiguous, month labels sort correctly and the
model preserves the source types. Have the participant explain the stock/flow,
blank, leap-year and filter-scope behavior of their calculations.

Keep a reviewable model definition and inspect changes before deployment. Have
Copilot validate it using supported tools, but distinguish source validation from
proof that deployed calculations execute and return the right results.

## Deploy, query and reconcile

Have the participant review Copilot's plan and target before approving deployment.
Confirm the completed model connects to their intended Lakehouse tables. On retry,
resolve and inspect the existing model before updating it rather than creating
another item blindly.

Ask "What evidence shows this model can actually read its source and answer a
question?" Require successful deployed queries and any necessary refresh or framing
checks through the supported toolchain. An accepted deployment alone is not proof.
For access or connection problems, involve the organizer rather than inventing a
connection or changing permissions without approval.

Compare exact counts and raw cents with the independent CSV controls in the
manifest. Compare CHF after independent two-decimal rounding. Include all years,
month ends, February 2024/2025, selected product/branch/market slices and invalid
filter tests. A full-period loan stock must use December 2025, not 24 summed months.
Claims reserve releases are signed; recoveries are subtracted once.
Require explicit blanks/reasons for unsupported scope and zero denominators.

## Troubleshooting and evidence

For an unexpected table or value, ask the learner to trace the actual source
binding, row meaning, date selection and filter scope before changing a formula.
For access errors, distinguish model query rights, source access, connection
identity and license. Let the participant explain what the evidence rules out.

Keep the complete model source/diff, dataset hash, query text/results, identity
context and refresh outcome privately. Reconcile existing event-test evidence
against AC-05; this text revision supplies no new live query or refresh result.

## Human checkpoint - approve progression to Challenge 3

Ask "What have you created between the tables and the report, what is it called,
and why?" Have the participant explain its Lakehouse connection, relationship
sketch and at least six business figures in their own words. Do not make recalling
DAX syntax the test.

Ask them to demonstrate deployed checks for 2024/2025, one and several months,
February/leap-year behavior, no-data selections, no previous-year comparator and
unsupported filters. Compare exact counts and independently rounded CHF amounts.
Check the chosen brief's rules: banking stocks use the selected declared month-end,
not summed snapshots; insurance ratios require aligned complete months and scope.
Zero/invalid denominators must not produce reassuring but false zeros.

Approve when the reusable model, reviewable source, explanations and independent
results agree. If a number is wrong, ask "Which assumption about grain, date or
filter scope would you inspect first?" Let the participant investigate with
Copilot before showing a reference formula. Record approval privately and direct
them to Challenge 3 only after the issue is resolved.
