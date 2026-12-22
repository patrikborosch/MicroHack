# Challenge 1 - From CSV to a trusted Lakehouse

[Home](README.md) | [Continue to Challenge 2](challenge-02.md)

## Goal

Your management team wants insights, but first your data needs a home. Choose the
banking or insurance scenario and work with GitHub Copilot to create a workspace
and a Lakehouse in Microsoft Fabric. Bring your CSV data into the Lakehouse, then
find a way to turn it into reliable Delta Lake tables, ready for analysis.

There is no prescribed implementation. Explore what Fabric offers and choose
an approach that suits your skills and the task. Whether you write code every day
or work mainly with business questions, your challenge is the same: understand
what happened, show that it worked, and explain why you chose that approach.

## Your challenge

1. **Meet your data.** Complete [host readiness](../resources/host-readiness.md),
   choose a scenario, and read its business brief. Explore the CSVs on your VM with
   Copilot. Use the [data dictionary](../datasets/dictionary.md) to understand the
   columns and what one row represents. The dataset manifest contains expected
   file checks, row counts and totals: ask Copilot how these can help you.
2. **Build your starting point.** Have Copilot propose a plan, then create your
   workspace on the **provided shared F16 capacity** and a Lakehouse within it.
   Review the names, signed-in account and proposed changes before approving them.
   Confirm the workspace is assigned to the right capacity. Use only your own
   resources, and reuse them rather than creating duplicates if you retry.
3. **Find a home for the CSVs.** Explore your Lakehouse with Copilot: where is the
   best place to put the original CSV files, and why? Once you understand your
   choice, have Copilot transfer your selected scenario's files from the VM.
   Check that all expected files arrived intact, not just that their names appear.
4. **Turn files into tables.** Research Fabric's capabilities with Copilot and
   find a method to create Delta Lake tables in your Lakehouse from those CSVs.
   Compare approaches before choosing one that fits your skills and requirements.
   Have Copilot explain the tradeoffs, help you implement your choice, and review
   the changes with you before running them.
5. **Prove your result.** Are all expected tables present? Do dates, amounts and
   identifiers have suitable data types? Do row counts and financial totals match
   the manifest, and do related records link correctly? Ask Copilot to help you
   check. Run the same load again and demonstrate that it does not duplicate data
   or change the expected totals. Keep a short record of your decisions and results
   without including passwords or tokens.

## Copilot is your learning coach, too

See [Working with Copilot throughout the MicroHack](../resources/copilot-instructions.md)
for optional guidance you can adapt for your conversation.

You do not need to know every Fabric feature or understand every line of code
before you start. Copilot is more than a code and artifact generator: ask it to
explain unfamiliar terms, point you to documentation, compare ideas, or quiz you
on what you have built. Check its answers against the documentation and your
actual results rather than accepting them at face value.

Try a prompt in your own words, such as:

> Be my learning coach as well as my development partner. Help me understand my
> chosen dataset and explore how to bring it into a Fabric Lakehouse and turn it
> into Delta Lake tables. Ask about my experience, explain the choices in language
> I understand, and let me make the decisions. Propose each step before making
> changes, use only my resources and the supplied capacity, and help me verify
> the results. Before I meet my coach, ask me to explain what I did and why.

## Coach checkpoint - explain it to unlock Challenge 2

A successful run is only half the challenge. Show your human coach your workspace,
Lakehouse, uploaded CSVs and resulting Delta Lake tables. Walk them through your
decisions in your own words:

- Where did you put the original files, and why does that location make sense?
- How did you create the tables, and why did you choose that approach?
- How do you know the data is complete and correct, including after a second run?
- What did you learn from Copilot, and how did you check its suggestions?

You do not need a code walkthrough to give a good explanation. A clear account of
your choices and evidence matters more than technical vocabulary. **Your coach
must approve this checkpoint before you move on to Challenge 2.**

Once your coach approves, click the **"Next..."** link in the upper-right corner
of the lab page to open Challenge 2, or use
[Continue to Challenge 2](challenge-02.md).

## Learning resources

- [Lakehouse overview](https://learn.microsoft.com/en-us/fabric/data-engineering/lakehouse-overview)
- [Microsoft Fabric documentation](https://learn.microsoft.com/en-us/fabric/)
- [Fabric REST API](https://learn.microsoft.com/en-us/rest/api/fabric/articles/)
