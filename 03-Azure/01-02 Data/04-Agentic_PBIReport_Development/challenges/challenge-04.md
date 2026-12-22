# Challenge 4 - From exploration to specification

[Home](README.md) | [Previous](challenge-03.md) | [Continue to the debrief](finish.md)

## Goal

You have built a working report by exploring, asking questions and refining your
ideas with Copilot. Now imagine handing the same task to a colleague who has not
seen your conversation. Could they reproduce your result without guessing?

This time, turn what you learned into a written specification for GitHub Copilot.
Rebuild the journey in a second workspace: from CSVs to Lakehouse tables, shared
business definitions and a management report. Describe the sequence, the expected
results and the checks that must pass before work moves on.

This is **specification-driven development**: agree what should happen and how
success will be demonstrated before asking the agent to implement it. The aim is
not a longer prompt. It is a clear, reviewable agreement that guides the work.

## Your challenge

1. **Create a clean starting point.** Have Copilot propose and, after your approval,
   create a second workspace on the **same provided capacity**. Confirm its identity
   and capacity assignment, and record how to distinguish it from your first
   workspace. Leave the first workspace and its working solution untouched. Do
   not create another capacity or use another participant's resources.
2. **Turn your experience into instructions.** With Copilot's help, write a
   specification in your exercise folder before building anything else. Use the
   same scenario and dataset version so that you can compare results. Describe the
   business purpose, inputs, intended outputs, chosen approach and order of work.
   Include enough detail to repeat the journey without access to your earlier chat.
   Reference the briefs, dictionary and manifest rather than copying their contents.
   Keep passwords and tokens out of the document.
3. **Define what "good" means.** For each stage, decide what must be checked, what
   counts as a pass and what evidence Copilot should record. These are your
   **quality gates**. Make them specific enough to catch an incorrect result, not
   just confirm that an item exists. Decide where Copilot can continue after a
   verified pass and where it must wait for human approval. Include what to do
   when a check fails, access is missing or a result cannot be verified.
4. **Review before you run.** Ask Copilot to identify ambiguities and missing
   requirements, without implementing anything. Improve the specification, then
   explain it to your human coach. **Get your coach's approval before starting
   the rebuild.** Save this agreed version so that later changes are visible.
5. **Let the specification lead.** Start a fresh Copilot conversation and supply
   the specification and its referenced materials, including the second
   workspace's identity. Ask for an execution plan first; check it against the
   specification before approving writes. Have Copilot build and verify each stage
   in sequence, recording the results against your gates. The second report must
   use the second workspace's data and business model, not quietly depend on the
   first workspace. A copied screenshot or a link to the original report is not
   a rebuild.
6. **Test the agreement, not just the output.** Compare both workspaces' counts,
   business figures and report behavior for the same selections. Exercise your
   retry instructions on a completed stage: does Copilot verify and reuse the
   correct resources without creating duplicates or changing totals? If something
   was unclear, stop, revise the specification and review the revised plan before
   continuing. Keep the agreed versions, execution evidence and a short account
   of what improved.

## What belongs in your specification?

Use these questions to shape your own document, not as a ready-made solution.

| Area | Questions your specification should answer |
| --- | --- |
| Purpose and boundaries | What are we building, for whom, and what must remain untouched? |
| Inputs and destination | Which dataset and definitions apply? Which workspace and capacity are allowed? |
| Sequence and dependencies | What must exist and be verified before the next stage begins? |
| Quality gates | What exact result is expected, how is it checked, and where is the evidence? |
| Approvals and failures | When must the agent ask, stop or report a blocker instead of guessing? |
| Safe retries | How should existing work be identified, checked and reused after an interruption? |

For example, "the report looks good" is difficult to verify. Which figures should
match which reference results, under which selections? Which interactions will a
person inspect? Separate checks Copilot can execute from checks that need human
judgment; do not let the agent mark a human review as passed on your behalf.

## Copilot is your learning coach, too

See [Working with Copilot throughout the MicroHack](../resources/copilot-instructions.md)
for optional guidance to supply alongside your specification in the fresh conversation.

Ask Copilot to help you express a requirement clearly, not just make it sound
technical. You can write a strong specification in plain language. Technical
participants can add executable checks; business participants can make the
definitions, expected outcomes and approval decisions precise.

Try a prompt in your own words, such as:

> Help me turn what I learned into a specification another Copilot conversation
> could follow without our chat history. Ask about missing decisions rather than
> inventing them. Help me define the sequence, measurable quality gates, evidence,
> approval points and safe retry behavior. Do not build anything yet. Once my
> coach approves the specification, I will use it to guide a rebuild in my second
> workspace.

## Coach checkpoint - explain what made the work repeatable

Show your coach the specification, the rebuilt solution and the gate results.
Be ready to explain:

- What did you need to write down that the first conversation had left implicit?
- How did the specification control the order of work and the decision to continue?
- Which checks prove the second solution works without depending on the first?
- What happened on a retry, and what would happen if a quality gate failed?
- Where did human judgment remain essential, and what would you improve next time?

The goal is not to claim that one document removes every uncertainty. Show how
explicit expectations made the work easier to review, verify and repeat.
**Your coach must approve this final checkpoint before you continue to the debrief.**

Once your coach approves, click the **"Next..."** link in the upper-right corner
of the lab page to open the finish and debrief, or use
[Continue to the debrief](finish.md).

## Learning resources

- [GitHub Copilot documentation](https://docs.github.com/en/copilot)
- [Microsoft Fabric documentation](https://learn.microsoft.com/en-us/fabric/)
