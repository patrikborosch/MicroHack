# Walkthrough 3 - Brief the management team

[Home](../README.md) | [Previous](../challenge-02/solution-02.md) | [Next](../challenge-04/solution-04.md)

## Coach brief - challenge the story, not the decoration

Read [the participant challenge](../../challenges/challenge-03.md). Ask the learner
to propose the story and page sketch before revealing any generated report.
There is no prescribed layout to copy; assess the report against the business
and design briefs.

| Ask the participant | Listen for / next coaching move |
| --- | --- |
| What decision should management make after seeing each page? | A purpose for overview and detail, grounded in the brief rather than visual variety. |
| Why is this visual a clearer answer than an alternative? | Deliberate comparison, trend or headline choices with readable labels and units. |
| What could a manager misunderstand even if every number is correct? | As-of dates, stock/flow, filter scope and synthetic-data limitations. |
| What happens when you change the year, select a product and reset? | Actual deployed interaction behavior and visible selections, not just a source validator result. |
| Which checked result supports this insight? | A reproducible number and selection, with no causal or real-world claims from synthetic patterns. |
| What did your revision make easier to understand or decide? | One meaningful, verified before/after improvement rather than only a cosmetic change. |

If stuck, ask them to read one page as a first-time manager and identify one
unanswered question. Next invite Copilot to critique that question's presentation.
Only if further help is needed, discuss one visual or interaction together, then
ask the learner to choose and justify the change. Do not redesign both pages
for them or give them ready-made insights.

## Build actual visuals

Read both the selected business brief and
[design brief](../../resources/report-design-brief.md). Review the deployed model's
exact field and measure names with the participant. Ask which business question
each visual answers and how it uses the verified semantic model. Expect two
populated pages with meaningful comparisons, trends, detail and selections,
not empty placeholders or hardcoded business numbers.

Ask how the reader will recognize units, as-of dates, unsupported selections
and synthetic data. Keep business calculations in the model rather than creating
competing definitions in visuals.

Have Copilot help preserve and validate the reviewable PBIR definition before
deployment. Review proposed changes and visual bindings together. Source validation
does not prove that the report renders correctly or displays the right values.

## Bind and deploy the reviewed definition

Ask "How will you prove this report uses your verified model from Challenge 2?"
Resolve the actual model and intended workspace, review Copilot's deployment plan
and obtain approval before writes. Confirm the deployed report's actual binding,
not only its display name.

On retry, inspect and reuse the intended existing report rather than creating
duplicates. Stop on ambiguous targets. Wait for deployment to complete and
investigate errors; an accepted request is not a working report.

## Render, test and iterate

Open the deployed report in Power BI and ask the participant to demonstrate it
against the actual model. A local preview or source check alone is not enough.
Ask "Which selections would expose a misleading result?"

Check titles, no error visuals, readable CHF/%/as-of values, complete-month
insurance behavior, default and reset filters, and totals against Challenge 2.
Select channel/claim-type/risk bars and confirm only intended scope is affected.
Initially show 2025 as requested by the design brief, then test switching to 2024
and resetting selections. If a year selection produces unexpected blanks, ask
which page, report or visual filters might conflict with it.
The model must also guard unsupported ad-hoc contexts. A schema validator cannot
prove interactions or numbers; do not declare AC-06 passed from its output.

Ask Copilot for a concrete revision: for example, clarify that a bank channel chart
shows activity rather than portfolio, or make the insurance partial-period warning
visible. Save a separate reviewable revision, inspect the changes, validate, redeploy,
render and compare. Save redacted before/after screenshots privately.

## Human checkpoint - approve progression to Challenge 4

Act as management and ask for a short demonstration of both deployed pages.
Ask "Which two insights should I take away, what supports them, and what should I
not conclude?" Expect one important limitation as well as two verified findings.
Ask them to change a selection and show that the result matches Challenge 2.

Review the actual semantic-model binding, both populated pages, accessible design,
CHF/%/date/status labels, visible synthetic notice and intended scope of filters.
Ask what changed after their first review and compare private before/after evidence.
Keep calculations in the shared model and retain reviewable PBIR source.

Approve based on working behavior and the learner's explanation, not a prescribed
layout or technical vocabulary. For a gap, ask a focused
question and let them investigate, revise, redeploy and demonstrate again.
Record approval privately, then direct them to Challenge 4. Do not send them to
cleanup or delete the solution: the next challenge needs it for comparison.
This editorial update adds no live binding, rendering or interaction evidence.
