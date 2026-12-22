# Challenge 2 - Engineer the business model

[Home](README.md) | [Previous](challenge-01.md) | [Continue to Challenge 3](challenge-03.md)

## Goal

Your tables are ready, but would two people using them calculate the same answer?

Management wants to compare performance across products and periods. Before
building a report, you need a consistent way to connect the relevant data and
agree what figures such as "balance" or "loss ratio" actually mean.

Explore with GitHub Copilot how Fabric and Power BI can help you make those
relationships and calculations reusable across reports. What needs to sit between
your Lakehouse tables and the visuals? Discover an approach, understand why it
fits, and be ready to explain your choice.

## Your challenge

1. **Start with the decisions.** Revisit your scenario's business brief. What
   would management want to understand? Choose at least six business figures
   from the brief and explain what each should mean before asking Copilot to
   calculate it. What should happen to each answer when someone selects a different
   month or product?
2. **Discover how the tables fit together.** Explore your Lakehouse tables and
   the [data dictionary](../datasets/dictionary.md) with Copilot. What does one
   row represent in each table? Which tables describe customers, products or
   dates, and which record business activity or balances? Have Copilot sketch the
   relationships, then question the design: could any of them duplicate amounts
   or make a filter affect the wrong figures?
3. **Find a shared home for the definitions.** Where should those relationships
   and calculations live so that different reports can use the same business
   rules? Research Fabric and Power BI's capabilities with Copilot, and check its
   suggestions against documentation. Ask what the proposed solution is called,
   what it does, and how it connects to your existing Lakehouse tables. Explore
   how it can use the data without creating an unnecessary extra copy. Explain
   why it fits your needs before asking Copilot to build it; involve your coach
   if you are unsure or a required capability is unavailable.
4. **Make your definitions usable.** Review Copilot's plan, then have it help you
   create and deploy your chosen solution in your workspace. Give business fields
   clear names, descriptions and appropriate formats, make dates useful for
   analysis, and keep technical identifiers out of the report author's way.
   Create your chosen calculations and ask Copilot to explain both their logic
   and any new language or terminology it introduces. Explore one month, several
   months and different products. Include dates or explanatory messages wherever
   a number needs that context, and save a reviewable definition of what you built.
5. **Challenge the answers.** Use Copilot to query what you have deployed, then
   compare its results with the dataset manifest's independent reference counts and totals.
   Check exact counts and CHF amounts rounded to two decimals. Try 2024 and 2025,
   one month and several, February across the leap year, a selection with no data,
   and a comparison with no previous-year value. Can every filter meaningfully
   apply to every calculation? An unavailable or misleading calculation should not
   masquerade as zero. Keep your saved definition and a short record of the checks,
   without passwords or tokens.

## Copilot is your learning coach, too

See [Working with Copilot throughout the MicroHack](../resources/copilot-instructions.md)
for optional guidance you can adapt for your conversation.

You do not have to arrive knowing the names of Fabric's features or how to write
formulas. Ask Copilot to explain a relationship with a small example, walk through
a calculation, or help you check
one result by hand. If you already know the basics, ask it to find a selection
that would expose a weakness in your design. Verify its explanations against the
brief, documentation and actual query results.

A question worth exploring: does adding a balance from January to a balance from
February tell the same kind of story as adding two months of transactions?
For a ratio, do the figures above and below the line cover the same period and
population? Use your scenario's definitions to decide, not just a plausible formula.

Try a prompt in your own words, such as:

> Help me make sure different reports give consistent answers from my Lakehouse
> tables. Start with the questions in my scenario brief and ask about my experience.
> Help me explore where shared relationships and business calculations should
> live in Fabric and Power BI, without making the decisions for me. Explain the
> concepts and names we discover, and show how we can independently check the numbers.
> Propose changes before deploying them, use my existing resources, and quiz me
> on the choices before I meet my coach.

## Coach checkpoint - explain it to unlock Challenge 3

Show your human coach what you have deployed and the results of your checks. Be ready
to explain in your own words:

- How do the tables relate, and what does one row in each business table represent?
- What did you create to share relationships and calculations across reports,
  what is it called, and why is it needed?
- How does it use your Lakehouse data?
- What do your business figures mean, and why do their calculations match the brief?
- What happens when dates or other filters change, and where are the limitations?
- Which results did you check independently, and what did those checks show?

A diagram, a worked example or a plain-language explanation is welcome. Reading
out a generated formula is not a substitute for understanding it. **Your coach
must approve this checkpoint before you move on to Challenge 3.**

Once your coach approves, click the **"Next..."** link in the upper-right corner
of the lab page to open Challenge 3, or use
[Continue to Challenge 3](challenge-03.md).

## Learning resources

- [Microsoft Fabric documentation](https://learn.microsoft.com/en-us/fabric/)
- [Power BI documentation](https://learn.microsoft.com/en-us/power-bi/)
