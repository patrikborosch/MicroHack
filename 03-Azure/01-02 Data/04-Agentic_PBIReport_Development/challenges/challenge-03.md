# Challenge 3 - Brief the management team

[Home](README.md) | [Previous](challenge-02.md) | [Continue to Challenge 4](challenge-04.md)

## Goal

You have reliable data and a business model. Now help management see what matters.
Work with GitHub Copilot to create a two-page Power BI report that answers real
questions from your chosen scenario, rather than simply filling a screen with charts.

You are the report's editor and storyteller. Copilot is your development partner
and learning coach, but you decide what the audience needs to understand and
whether the finished report makes that clear.

## Your challenge

1. **Find your story.** Read your business brief alongside the
   [report design brief](../resources/report-design-brief.md). Which questions
   should an executive answer at a glance, and where might they want to explore
   further? Discuss ideas with Copilot and sketch an overview page and a detail
   page. Be ready to explain what each page is for.
2. **Design for understanding.** Explore with Copilot how best to communicate
   your measures: what makes a comparison clear, a trend useful or a headline
   number meaningful? Choose visuals and interactions that serve those questions.
   Follow the design brief, but make deliberate choices about layout and emphasis.
   Think about readable labels, accessible colors, CHF and percentage formats,
   dates, filter selections and the visible synthetic-data notice.
3. **Bring the report to life.** Have Copilot propose and create the report using
   your semantic model from Challenge 2. Review the proposed changes before
   approving them. Keep business calculations in that model rather than inventing
   different versions inside visuals. Preserve the reviewable PBIR report
   definition, and have Copilot check it before deployment. Confirm that the
   published report connects to your intended semantic model. Empty pages or
   placeholders do not tell your story: populate both pages with actual data.
4. **Explore as your audience would.** Open the deployed report in Power BI.
   Change periods and products, select chart elements and reset the selections.
   Do the right visuals respond, and can you tell what is filtered? Compare the
   displayed numbers with your verified Challenge 2 results. Check that dates,
   unavailable calculations and filters that do not apply are clearly explained.
   Ask Copilot to help investigate any mismatch rather than explain it away.
5. **Make one meaningful improvement.** Review the first version critically.
   Give Copilot specific feedback about something that could confuse the audience
   or make a decision harder. Review the resulting changes, redeploy and check
   the report again. Keep the report source and before/after screenshots privately,
   without credentials or sensitive details. Explain why the revision is better,
   not merely different.
6. **Prepare your management briefing.** Choose two insights supported by the
   report and one important limitation. Show which numbers and selections support
   each insight. Remember that these are synthetic scenarios: a pattern in the
   exercise data is not evidence for a real banking or insurance recommendation.

## Copilot is your learning coach, too

See [Working with Copilot throughout the MicroHack](../resources/copilot-instructions.md)
for optional guidance you can adapt for your conversation.

You do not need to be a designer or a developer to question a report. Ask Copilot
to explain why it suggested a visual, offer a different way to communicate the
same finding, or act as a manager seeing the page for the first time. Treat those
suggestions as ideas to evaluate, not automatic design decisions.

Start with "What question does this answer?" rather than "Which chart can I add?"
If a filter changes one figure but cannot meaningfully change another, how will
your reader know? A polished page can still tell the wrong story.

Try a prompt in your own words, such as:

> Be my report-development partner and learning coach. Help me turn the business
> brief and my verified semantic model into a clear two-page management report.
> Ask which decisions the audience needs to make, explain your design suggestions,
> and let me choose. Propose changes before deploying, help me test the actual
> report, and challenge me to improve the first version. Then help me rehearse
> a briefing that explains both the findings and their limitations.

## Coach checkpoint - tell the story to unlock Challenge 4

Present the deployed report to your human coach as if they were your management
team. Demonstrate both pages and their interactions, then explain:

- Which questions does the report answer, and why did you choose this design?
- What are your two insights, and which verified figures support them?
- How do filters affect the story, and what should the audience not conclude?
- What did you change after reviewing the first version, and why is it better?

Use your own words and show the report working. Clear reasoning matters more
than technical vocabulary or visual complexity. **Your coach must approve this
checkpoint before you move on to Challenge 4.**

Once your coach approves, click the **"Next..."** link in the upper-right corner
of the lab page to open Challenge 4, or use
[Continue to Challenge 4](challenge-04.md). There you will turn your discoveries
into a specification and use it to guide a rebuild in a second workspace.

## Learning resources

- [Power BI report projects](https://learn.microsoft.com/en-us/power-bi/developer/projects/projects-report)
- [Fabric skills](https://github.com/microsoft/skills-for-fabric)
