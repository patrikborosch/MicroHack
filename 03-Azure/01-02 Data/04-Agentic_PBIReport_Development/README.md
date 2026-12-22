# Agentic Power BI Report Development

**Testing - source-authoring preview, not event-ready.** Build a management report
with GitHub Copilot, then prove its numbers. Choose a wholly synthetic bank or
insurer and complete the same journey: local CSVs, Lakehouse Files, typed Delta
tables, an explicit semantic model, and a populated PBIR report in Microsoft Fabric.
This is GitHub Copilot accessing Fabric, not the built-in Fabric Copilot experience.

## Objectives

Learn to give an agent bounded tasks, approve its plan, review source/diffs, and
challenge its results. Explain fact grains, stock versus flow, filter scope, DAX
reconciliation, report design, and the difference between creating an item and
proving that it works. Manual portal experimentation is welcome.
Turn those discoveries into a written specification with a defined sequence,
quality gates and approval points, then use it to guide a rebuild in a second
workspace.

```mermaid
flowchart LR
  CSV[Both synthetic scenarios on your VM] --> Files[Selected CSVs in Lakehouse Files]
  Files --> Notebook[Reviewed and executed notebook]
  Notebook --> Delta[Validated Delta star generation]
  Delta --> Model[Explicit Direct Lake model and DAX]
  Model --> Report[Two-page PBIR management report]
  Review[Human review and Git checkpoints] -.-> Notebook
  Review -.-> Model
  Review -.-> Report
```

## General prerequisites

Organizer: complete [provisioning and release gates](labautomation/README.md)
before admitting participants. Each participant needs a separate Windows VM,
identity and resource group, valid Power BI authoring entitlement, a GitHub Copilot
seat and an approved available model. Organizers configure and preflight the
permissions that let participants create workspaces and assign them to the
designated shared F16 capacity. Organizers do not need to pre-create or assign
participant workspaces: participants use GitHub Copilot to perform both steps in
Challenge 1. Each participant uses a separate workspace. Shared F16 compute does
not provide an author license or isolate workspaces.
This portal branch retains its existing organizer-approved setup: shared deployment
grants every assigned participant capacity Admin alongside the deployment principal.
That is broader than workspace assignment and permits changes affecting other
participants. Participants must not change shared capacity settings; organizers
must preflight workspace permissions and the resulting isolation limitations.
VMs are private, reached through shared Azure Bastion; deployment hooks use
platform inputs and checked-in nonsecret settings, not a private config mount.

Participant: know basic tables, relationships and aggregations. Start with
[host readiness](resources/host-readiness.md), inspect the local
[datasets and dictionary](datasets/README.md), and choose the
[banking](resources/banking-business-brief.md) or
[insurance](resources/insurance-business-brief.md) brief. Both datasets must already
be checksum-valid on the VM. Never upload real customer or participant information.

The MicroHack targets a half-day format. English is the proposed delivery language.
The reporting currency is CHF. Counts and KPI definitions are versioned
implementation proposals pending business review.
No regulatory, actuarial or accounting-policy compliance is claimed.

## Challenges

The [participant home](challenges/README.md) is the published learner entry point.

1. [From CSV to a trusted Lakehouse](challenges/challenge-01.md)
2. [Engineer the business model](challenges/challenge-02.md)
3. [Brief the management team](challenges/challenge-03.md)
4. [From exploration to specification](challenges/challenge-04.md)

[Finish and debrief](challenges/finish.md).

## Coach solutions - spoilers

The separate [coach home](walkthrough/README.md) introduces these references.

1. [Lakehouse walkthrough](walkthrough/challenge-01/solution-01.md)
2. [Semantic-model walkthrough](walkthrough/challenge-02/solution-02.md)
3. [Report walkthrough](walkthrough/challenge-03/solution-03.md)
4. [Specification-led rebuild walkthrough](walkthrough/challenge-04/solution-04.md)

Solutions contain source-generating aids, not screenshots or evidence of a tested
tenant journey. Keep walkthrough content out of participant starter packages.
This repository overview, contributor guide, tests and deployment automation are
not audience downloads. Published student and coach pages have separate navigation;
download ZIPs carry supporting assets, not the lesson/walkthrough Markdown pages.

## Learning resources

- [Microsoft Fabric documentation](https://learn.microsoft.com/en-us/fabric/)
- [Direct Lake overview](https://learn.microsoft.com/en-us/fabric/fundamentals/direct-lake-overview)
- [Power BI projects](https://learn.microsoft.com/en-us/power-bi/developer/projects/projects-overview)
- [Fabric skills and authoring tools](https://github.com/microsoft/skills-for-fabric)
- [GitHub Copilot CLI](https://docs.github.com/en/copilot/concepts/agents/about-copilot-cli)
