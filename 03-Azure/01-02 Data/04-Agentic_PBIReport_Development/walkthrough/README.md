# Coach guide - Agentic Power BI Report Development

Coach the reasoning, not just the result. Participants should discover, choose,
explain and verify their approach with Copilot; the coach challenges that reasoning
rather than announcing the implementation. A business explanation, sketch or worked
example is as valid as a code explanation.

These are coach-only reference approaches, not scripts to give participants.
They do not establish live acceptance of the revised four-challenge journey.
Use the [release checklist](../resources/release-gates.md) to record actual evidence,
including organizer-reported testing. Keep these pages and solution sources out
of participant starter content and participant portal navigation.

## Coach walkthroughs

1. [From CSV to a trusted Lakehouse](challenge-01/solution-01.md)
2. [Engineer the business model](challenge-02/solution-02.md)
3. [Brief the management team](challenge-03/solution-03.md)
4. [From exploration to specification](challenge-04/solution-04.md)

## Ask first; reveal only the next useful hint

Start with "What are you trying to achieve?" and "What have you tried or checked?"
Ask about the participant's experience rather than assuming coding knowledge.
Listen to their explanation before choosing one question from the relevant
walkthrough. Do not turn the question bank into a rapid-fire exam.

Use this progression when someone is stuck:

1. Ask them to restate the business need, their expectation and what they observed.
2. Ask which brief, documentation page or result could help them investigate.
3. Offer a small conceptual hint or suggest a question they could explore with
   Copilot; let them propose and test the next step.
4. If they still need help, ask whether they want a narrow worked example.
   Explain only the blocked concept, then ask them to apply it and show the result.

Do not paste a complete solution, reveal later challenges early or let Copilot
answer every checkpoint question on the participant's behalf. Once participants
have discovered a concept, use its proper name and help them understand it.
Questions should be supportive and challenging, not a guessing game.

Pause unsafe writes immediately. For missing access, unsupported capabilities or
item-policy conflicts, involve the organizer rather than asking learners to
bypass controls. Do not penalize a learner for a broken lab environment.

## Challenge boundaries and coach approvals

| Challenge | Coach focus | Before progressing |
| --- | --- | --- |
| 1 | Why this file location and loading approach? How are correctness and safe reruns demonstrated? | Participant shows their workspace, Lakehouse, intact inputs, typed Delta tables and reconciled second load. Do not require the reference notebook implementation. |
| 2 | How can reports share trustworthy definitions? What happens when dates or filters change? | Participant explains the discovered semantic model and calculations, with independent deployed-query checks. Do not name the solution before they explore the need. |
| 3 | What management decision does each page support? Could a correct number still mislead? | Participant demonstrates two working pages, two supported insights, one limitation and a meaningful verified revision. Then approve progression to Challenge 4. |
| 4 | Could a fresh conversation execute this agreement without hidden assumptions? | Approve the specification before the rebuild, then review the rebuilt solution, gate evidence, comparison and retry before the debrief. |

Approval belongs to the human coach, not the agent. Record the reviewed artifact
or specification version, evidence, remaining issue and approval privately.
If a checkpoint is incomplete, agree one focused next action and review again.
Textual checkpoints do not themselves implement portal access control.

## Reference implementation and preparation

Use the [dataset contract](../datasets/README.md),
[dictionary](../datasets/dictionary.md) and
[report design brief](../resources/report-design-brief.md) when reviewing learner
results. Walkthrough 1 is loading-tool-neutral. The explicit Direct Lake model
and PBIR helpers in later walkthroughs are coach references; participants need not
reproduce the helper commands. Loading methods must meet the same data and retry checks and stay
within event permissions. Resolve any policy conflict with the organizer before
execution; open exploration does not grant permission to create extra item types.

Technical examples assume a separately prepared coach working folder and the full
coach source package. Paths such as `C:\LabWork` are coach-local examples, not
extra participant setup requirements. Review scripts before use and resolve actual
identities and resource IDs; never paste credentials into chat or public evidence.

The platform's Coach download includes source-generating aids, reconciliation
queries and report examples. Walkthrough Markdown stays on the published coach
pages; keep those pages open when using the downloaded source. Participant lesson
pages, deployment automation, repository tests and contributor instructions are
not part of that download.

Organizer preparation is maintained separately in the repository's
`labautomation\README.md` and `labautomation\organizer-readiness.md`; it is not
shipped to participant VMs or in either audience download. Complete that
preparation and an independently reviewed, separately authorized pilot before
admitting participants. The revised Challenge 4 page still needs publication
integration. Never treat a completed source generator as live proof.

Debrief what participants learned and how they could apply the approach in their
organization. Do not assign resource deletion or export as a participant task.
Organizers own [cleanup and retention](../resources/cleanup.md), including both
workspaces; do not delete the first solution to test the second one's independence.
