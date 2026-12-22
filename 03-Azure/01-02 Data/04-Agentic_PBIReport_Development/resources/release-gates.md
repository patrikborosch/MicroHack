# Release gates and evidence - organizer working checklist

Last reviewed: **2026-12-22**.

This is a living checklist for organizers and maintainers, not participant content
or the specification participants create during the exercise. Existing AC IDs are
retained; AC-13 and AC-14 cover the new challenge and portal delivery.

The organizer has reported that the lab has been tested. The old blanket statement
that no live criterion has passed is not a current assessment and has been removed.
Record which revision, environment and checks that testing covered before assigning
individual PASS results. An absent evidence reference means evidence still needs
to be recorded or reconciled, not that testing never happened.

**Previous branch-sync scope:** merge fork `main` at
`c8c8a92acf514455164404f5b2756826e26a51fd` into the portal's fixed source branch,
`patrikborosch-agentic-power-bi-microhack`, retaining its eight unique commits.
The reviewed content commit `3451b4bc22fea690cbb4f19a93cd0266db491ebc` and deployment
fix commit `cb2f3d815d795267c1870379199d2976e8cd7262` were already pushed to the fork;
this branch sync corrects the source-branch mismatch. Merge commit and target push
confirmation are PENDING in this pre-commit record. Portal refresh/import,
publication, audience separation and live readiness remain unverified.

The user explicitly confirmed retaining the portal branch's existing participant
capacity-Admin setup and reconciling documentation/warnings only. Existing frozen
package/profile setup, activation-group exception and immutable source pins are
preserved; no new VM, policy or portal setup is implemented by this merge.

**Previous navigation correction (2026-12-22): restore the original Markdown navigation labels.**
The branch sync above is now remotely confirmed at
`384c668cceff0bb2a8bc8aaffb9210edfd7adb2f`; its pre-commit notes remain historical.
The user withdrew the custom-label/native-approval integration request and accepted
the current behavior. Restore `Home`, `Previous` where applicable, and `Next` in
the top paragraph of all four challenges; retain all lower `Continue to Challenge`
and debrief links exactly as previously published. This is a Markdown-only label
correction, not a portal action binding. Header visibility after import and native
approval behavior remain unverified. Commit/push confirmation is pending in this
pre-commit record; no portal import, submission or approval is performed here.

**Current scope (2026-12-22): publishing the narrowly scoped VM comfort changes.**
Navigation correction `3435cd92a42886d4bd0aac2d1b158bc92a962cbc` is now remotely
confirmed. Local bootstrap changes install the official, initially pinned GitHub
Copilot App machine MSI, add its profile-aware desktop icon alongside CLI/VS Code,
and suppress Server Manager's automatic logon display without disabling management
features. The user's latest decision, "Install the app. I don't have an issue if it
updates.", supersedes disabling App updates. Only the App executable is excluded
from the frozen profile inventory; other tool/profile/update controls, skills/MCP,
image/source pins and access policy remain unchanged. No App updater setting,
private App state, WebView2 servicing policy or other shared system update policy
is written. Server 2022 installation, GUI startup/sign-in and restart/version
behavior require fresh-VM runtime acceptance, not an assumption of incompatibility.
The user now authorizes committing exactly the five VM-comfort setup/test/doc
files and normally pushing the portal's configured fork branch,
`patrikborosch-agentic-power-bi-microhack`. Commit/push confirmation is PENDING
in this pre-commit record. No PR, live provisioning, portal import, existing VM
change or setup/student/image pin refresh is authorized. Other tasks stay pending.

## Review after every change or activity

1. Read this checklist when starting or resuming work on the MicroHack.
2. After each correction, implementation, test or other activity, identify the
   affected AC IDs and review the related participant, coach and organizer material.
3. Update the current record and affected change-log entry. Distinguish a text edit,
   an agreed decision, implemented setup and observed test results. If there is no
   release impact, record that the impact review found none.
4. Mark affected earlier results **NEEDS RECHECK** when behavior, requirements or
   evidence assumptions change. Preserve what the previous result actually covered.
5. Record the next unresolved action and carry this checklist into session handoffs.
   Review it after authorized validation; do not run deployments, alter infrastructure
   or expand the task's scope merely to fill a checklist row.

Use **PASS** or **FAIL** only for an executed check with an expected result and
observed evidence. Use **USER-REPORTED** for organizer-supplied results,
**PENDING** for outstanding work or evidence, and **NEEDS RECHECK** for an affected
previous result. "Text updated" is not a runtime PASS. Independent release review
remains separate from implementation.

## Acceptance checklist

| ID | Acceptance condition | Current record / next check |
| --- | --- | --- |
| AC-01 | Four discovery-led challenges, matching coach guidance, finish and navigation; no future-task spoilers in shared Copilot guidance. | The four-challenge participant and coach content is integrated into the repository for the portal trial, including the fourth coach-walkthrough link. Question-first support, graduated hints and human checkpoints retained. Commit/push confirmation and portal publication/verification PENDING. |
| AC-02 | Both synthetic CHF scenarios retain their documented tables, relationships, dataset versions and independent reference controls. | Data and generator unchanged in this text-editing session. Retain prior results against their actual dataset revision; reconcile test evidence. |
| AC-03 | A fresh participant VM contains both intact scenarios, manifest, dictionary and briefs; validation succeeds without modifying files. Each CSV remains below 25 MB and each scenario below 50 MB. | Readiness text retains the validation command. No fresh VM check performed here; reconcile existing evidence and recheck when staging changes. |
| AC-04 | Participants create their workspace on the supplied capacity and their Lakehouse, choose a file landing location and loading method, produce complete Delta Lake tables, and demonstrate unchanged counts/totals on rerun. | Walkthrough 1 offers a balanced, question-led comparison of Notebooks and Dataflows Gen2 only as a graduated hint after exploration, without code examples or a required method. Both face the same outcome checks; environment/skill support and policy compatibility still need verification under AC-09. |
| AC-05 | Participants discover and explain the shared business layer, deploy the intended explicit semantic model, implement at least six business calculations and verify results independently. | Coach questions preserve discovery before naming the model/DAX. Walkthrough 2 now uses plain-language modeling, binding, deployment and verification guidance instead of URLs, API instructions or code examples. Date/scope/control checks retained. Reconcile runtime evidence. |
| AC-06 | Two populated report pages use the intended model, display reconciled values and meaningful interactions, and demonstrate a reviewed improvement and defensible insights. | Coach walkthrough adds management questions, hints, two insights/one limitation and human approval before Challenge 4 instead of cleanup. Existing report evidence must be matched to the reviewed revision; no new render test performed here. |
| AC-07 | Shared and participant deployments support a mixed cohort of new and already complete labs, safe retries and interrupted recovery without suppressing real failures or exposing credentials. | Fixes committed to fork branch `patrikborosch-lab-deployment-rerun-fixes`, commit `cb2f3d815d795267c1870379199d2976e8cd7262`. Prior offline checks were reported; current platform-hook fixture limitations and live rerun evidence remain to be resolved. |
| AC-08 | Assigned participant identities have the required authoring entitlement, Copilot/model access and permissions to create and capacity-assign both workspaces under this branch's approved access policy. | Existing participant capacity-Admin setup retained by explicit user confirmation during branch sync; not a least-privilege assignment grant. Participants still create their own workspaces. Record tested access privately, including the second workspace, and reconcile broader shared-capacity privileges with AC-09/AC-10. |
| AC-09 | Item-creation permissions support the approved learner approaches while enforcing the agreed resource boundaries; any managed dependencies are accounted for. | NEEDS RECHECK: user explicitly includes Dataflows as a learner choice, which requires revisiting the original four-item-type restriction and checking event capabilities/permissions. No policy was changed here; do not silently relax controls or claim instructions enforce them. |
| AC-10 | Participants cannot access one another's workspaces or VMs; neither rebuild nor retries cross participant boundaries, and secrets are not shared. Reassess isolation and disruption risks under the retained shared capacity-Admin policy. | NEEDS RECHECK: original no-participant-capacity-admin condition was superseded by the user-directed 2026-11-25 change, retained explicitly during this merge. Shared capacity administration can affect other participants; no isolation or disruption test performed here. |
| AC-11 | VS Code Agent, Copilot CLI and GitHub Copilot App each have a working desktop entry point, individual sign-in, exercise-folder access and the required Fabric skills. | Existing frozen bundles and per-profile initializer retained. Local source installs the official App MSI with signature/version checks, creates all three desktop entry points and suppresses automatic Server Manager display. Latest user decision allows normal App updates; other tooling/update policies are unchanged. Offline checks passed, but fresh Server 2022 installation/startup, three desktop launches, App folder registration, individual sign-in, Core MCP and restart/version acceptance remain PENDING. Do not infer working authentication/authoring from source checks. |
| AC-12 | The complete four-challenge journey fits the half-day format at the intended cohort size, with organizer-owned cleanup and an independent readiness review. | Half-day is the agreed format. Measure pacing and shared-F16 concurrency for the revised journey. Cleanup text assigns both workspaces and infrastructure to organizers; reconcile teardown evidence. |
| AC-13 | After creating a second workspace, participants write a specification before rebuilding, obtain coach approval, execute it in a fresh conversation, record quality-gate results and compare outcomes without depending on the first workspace. | New coach solution covers the agreement, measurable gates, both human checkpoints, fresh-chat execution, actual dependency checks, independent controls and completed-stage retry. End-to-end pilot PENDING; no runtime PASS added. |
| AC-14 | Participant-facing supporting documents open from the MicroHack portal on a laptop; published navigation includes Challenge 4, while coach and organizer material remain separate. | 2026-12-22 source audit: supporting Markdown targets exist in review copies, but portal routes/publication remain unverified. Local packaging tests model files in a prepared tree, not the real importer. Newly added coach-to-participant links conflict with that model's audience exclusions; organizer-only documents also need explicit audience review. Obtain an actual failing portal page/link and inspect import behavior before changing addresses. |

## Current change and follow-up log

The user-directed access change on 2026-11-25 grants every subscription participant
capacity Admin, as in the neighboring lab. This replaces the earlier Contributor
setup and conflicts with AC-10's original no-shared-capacity-admin condition; it
does not constitute a pass. Independently validate the remaining workspace/VM
isolation assertions, shared-capacity disruption risk and AC-09 ItemCreation
enforcement with participant capacity-admin privileges before admission.

| Date | Change / activity | Affected gates | Follow-up |
| --- | --- | --- | --- |
| 2026-12-22 | Implemented scoped VM comfort source changes after latest user decision explicitly allowed normal App updates, superseding the earlier disable-updates prerequisite. Official App `1.8.0` machine MSI checksum/signature and installation/shortcut metadata inspected read-only; bootstrap checks publisher/signatures/version, preserves a valid newer App on retry, and adds a profile-aware App icon. Other tooling remains frozen. Server Manager preference creation avoids recreating an existing registry key, preserves unrelated values and fails explicitly on write/read-back errors. User subsequently requested committing/pushing only these five files to the configured portal fork branch. | AC-03, AC-07, AC-11 | Offline checks: 69 profile/setup assertions on Windows PowerShell 5.1 and 72 existing helper assertions on PowerShell 7. Includes App install/retry/newer-version/signature/error cases, three desktop shortcuts, launch failure propagation, App inventory exclusion and registry preference preservation. Fresh-VM Server 2022, sign-in and restart/version acceptance PENDING. Commit/push await remote confirmation in this pre-commit record; no live VM, provisioning, portal, update-policy or other deferred-task changes. |
| 2026-12-22 | User-directed scope change: restored the original top `Home`/`Previous`/`Next` Markdown labels on Challenges 1-4, leaving lower Continue and debrief links and all other challenge text unchanged. Custom descriptive labels bound to native approval are no longer requested. | AC-01, AC-12, AC-14 | Verify source headers and unchanged bodies, then commit and normally push only these four pages and this checklist to the configured portal branch. Do not claim import visibility or native approval integration. Fork main is intentionally not synchronized in this narrow pass. |
| 2026-12-22 | Investigated the earlier upper-left and bottom native approval navigation request. Organizer preview on FE/BE `1.11.0+2fd4cf9` supplied no participant action binding; public legacy code was not treated as evidence for the current application. No submission, approval or portal import performed. | AC-01, AC-12, AC-14 | Earlier implementation blocker superseded by the user's narrower Markdown-only restoration request above. Portal rendering and native-action semantics remain unverified; no invented routes or reserved syntax added. |
| 2026-12-22 | Portal source was identified as fixed to `patrikborosch-agentic-power-bi-microhack`, not fork `main` or the rerun-fixes branch. Merging fork main `c8c8a92acf514455164404f5b2756826e26a51fd` into former portal head `998331174aecdea2e3b537db4c55b1cd1cb06b2f` in an isolated worktree. Retained existing redacted diagnostics, native secure parameters, frozen setup and temporary activation defaults alongside retry/idempotency fixes and all four reviewed challenges. User explicitly confirmed retaining participant capacity Admin; reconciled documentation accordingly. | AC-01, AC-07, AC-08, AC-09, AC-10, AC-11, AC-14 | Target push and resulting merge SHA await remote confirmation in this pre-commit record. User refreshes the existing import only after verified push. No portal refresh, provisioning, source-pin update or live readiness result claimed. |
| 2026-12-22 | Integrated exactly 16 selected reviewed Markdown files into the repository for the user-led portal trial; added the missing fourth coach-walkthrough link in the root README. Review source copies, deployment scripts, datasets, source pins and all setup remain unchanged. Commit and normal fork push requested; remote confirmation PENDING in this pre-commit record. | AC-01, AC-03, AC-05, AC-06, AC-09, AC-11, AC-12, AC-13, AC-14 | Confirm the pushed revision separately, then inspect actual participant/coach portal sessions after the organizer restarts/imports. Portal links, four-challenge packaging, audience filtering, VM content/setup and policy compatibility remain pending; no runtime PASS added. |
| 2026-12-21 | README now describes permission-based workspace creation, half-day delivery and four challenges; old source/release section removed. | AC-01, AC-08, AC-12 | Review remaining preview wording and notebook-specific overview diagram for consistency; do not infer current readiness from old labels. |
| 2026-12-21 | Challenges 1-3 rewritten for mixed technical/business audiences, discovery, Copilot as learning coach, evidence and mandatory human coach checkpoints. | AC-01, AC-04, AC-05, AC-06 | Coach alignment now reflected in review copies; evaluate the revised learning journey in the authorized pilot. |
| 2026-12-21 | Challenge 4 added; Challenge 3, indexes, debrief and second-workspace cleanup references adjusted. | AC-01, AC-08, AC-10, AC-12, AC-13, AC-14 | Coach coverage now drafted; verify second-workspace permissions/isolation and update portal navigation during integration. |
| 2026-12-21 | Participant finish emphasizes reflection and future organizational use; cleanup guide is organizer-facing. | AC-01, AC-12 | Keep deletion/export duties out of participant material; do not promise download capabilities not confirmed by the platform. |
| 2026-12-21 | Readiness reordered VM-first; three Copilot tools and skill discovery added; participant initialization-script and technical-version checks removed. | AC-03, AC-08, AC-11 | VM/image changes deferred. Verify skill readiness and any required per-user preparation without assuming the text change implements it. |
| 2026-12-21 | Shared Copilot guidance rewritten, linked from all challenges, then stripped of later-challenge previews and the final explanatory section. | AC-01, AC-14 | Verify links in the portal once publishing behavior is known. Guidance is optional and not automatically activated by its filename/location. |
| 2026-12-21 | Portal-link issue distinguished from VM-local file access. | AC-14 | Obtain the failing portal page, establish supported document publishing/routes and verify links from a participant laptop. |
| 2026-12-21 | Release checklist updated to the current four-challenge design and recurring impact-review process. | AC-01 through AC-14 | Continue updating this checklist after subsequent activities; do not turn pending evidence into a PASS without a result. |
| 2026-12-21 | Compared coach guide and walkthroughs with all four participant challenges and scenario/design briefs; added question banks, graduated hints and evidence-based approvals while retaining technical references. Created Walkthrough 4 and corrected Challenge 3 progression. | AC-01, AC-04, AC-05, AC-06, AC-09, AC-10, AC-12, AC-13, AC-14 | Review-copy editorial work only. Integrate and publish coach-only materials deliberately; pilot the revised experience. Do not expose reference answers upfront or treat the original loader's markers as universal requirements. |
| 2026-12-21 | Local Markdown-link check: all 25 document links across the coach guide and four walkthroughs resolve in the review copies. New coach solution opened on canvas. | AC-01, AC-14 | Narrow local check only; helper-source assets, portal publishing/routes and live learner execution were not validated by this check. |
| 2026-12-21 | User-directed: removed all notebook hints, commands, API links and loader-specific layout/marker requirements from Walkthrough 1. Replaced them with method-neutral planning, execution, reconciliation and recovery guidance; Dataflows explicitly accepted subject to environment support. Updated coach index and Walkthrough 2's inherited-loader assumption. | AC-01, AC-04, AC-05, AC-09 | Review-copy text only. Verify Dataflow capability and required item permissions during authorized setup work; retain discovery-first coaching and identical correctness/rerun standards for every approach. |
| 2026-12-21 | User refinement: Walkthrough 1 now suggests both Notebooks and Dataflows Gen2 through comparison questions after initial discovery, with no code examples and no preferred solution. | AC-01, AC-04, AC-09 | Supersedes the previous removal of all notebook hints, not the removal of implementation code. Confirm environment, permissions and Copilot support for the chosen approach; no setup changes or runtime validation performed. |

## Evidence handling

VM-comfort checks (2026-12-22): Server Manager registry operations were mocked;
creation, repeated application, preservation of unrelated values and explicit
write/read-back failures were exercised without changing this machine's registry.
The two existing CLI/VS Code shortcut arguments and exercise directory are
preserved while the common launcher adds App mode. Initializer, image/source pins
and deployment hooks are unchanged; the resolver adds only the pinned App MSI.
The helper suite
requires PowerShell 7 (`Test-Json` is unavailable in Windows PowerShell 5.1);
the actual profile/setup suite passed on Windows PowerShell 5.1. No guest logon,
MSI installation or App authentication/authoring was tested. The downloaded MSI
was opened read-only, and its main executable was extracted only into OS temp.
The production signature/version helpers accepted the actual GitHub-signed MSI
and executable (`1.8.0`, MSI file version `1.8.0.0`). Neither installer nor App was
executed. The download and extraction artifacts were removed.

Publication-path inspection: `main.bicep` embeds its local `bootstrap.ps1`;
`Get-LabGuestConfiguration` embeds the local resolver/initializer and bootstrap
fingerprint. The unchanged `SourceRef` pins student files, not these setup scripts.
The portal must refresh/reimport a bundle containing this revision before fresh
VM provisioning can use it; this record does not verify its cached bundle.
Already provisioned VMs are not updated by a repository push. Existing bootstrap
fingerprint guards require a reviewed clean rebuild for changed guest payloads;
do not bypass those guards or refresh unrelated pins.

Branch-sync checks (2026-12-22): merged helper tests passed 72 offline assertions;
an OS-temp provider-double harness passed 42 assertions covering native CLR secure
parameters, the retained participant Admin roster, transient-read retry/exhaustion,
tag-key casing, complete reuse, mixed recovery, pending/lost-response convergence,
fail-closed unknown/ownership states and redacted diagnostics. All six deployment
PowerShell scripts parsed. These are merge-integration checks, not Azure/Fabric
deployment, actual portal import or live readiness results. Existing platform-hook
fixtures still need final-state provider doubles for the idempotency path.

Link audit (2026-12-22): scanned 90 relative link occurrences across review
Markdown. Five missing targets belong to the organizer automation guide and were
not copied into this Markdown-only review set; they are not demonstrated portal
failures. Participant/coach supporting Markdown targets exist locally. Windows
file-existence checks do not prove case-sensitive web resolution or rendered
portal behavior.

Organizer recalled the first failed readiness link appearing to target a local
Windows banking path. Treat this as USER-REPORTED, not a captured destination.
Current readiness review copy uses relative Markdown document links, not local
file hyperlinks. An open MicroHack content-management tab was discovered, but
two read-only browser observations returned PAGE_CHANGED/document unavailable;
the tab was released without modifications. Portal routing and imported content
version therefore remain unverified. No more URL guessing or publication changes
were performed.

Read-only inspection of the deployment-fix worktree's content-preparation
configuration and packaging tests found that the tests explicitly model packaging,
not the platform importer. Their model excludes participant challenge pages from
the coach side; our new coach-to-participant links therefore need an audience-aware
resolution. The model also retains shared resources, including documents now
designated organizer-only; verify audience filtering before publication. Updated
review copies are now integrated into the repository for the portal trial, but
import and publication are unverified. The local packaging model still expects
three challenges rather than four. AC-01/AC-14 remain pending portal
verification; no speculative URL replacements made.

Editorial review (2026-12-21): removed code examples, technical endpoint paths,
test commands and helper/example source links from Walkthrough 3. Replaced them
with plain-language report creation, binding and verification guidance; retained
internal navigation and the design-brief link. AC-01/AC-06 reviewed: source
validation, deployed rendering, filter checks and before/after evidence remain
required; no runtime result added.

Editorial review (2026-12-21): removed technical URLs, API payload/endpoint
snippets, helper commands and source-code links from Walkthrough 2. Retained
internal page navigation, discovery-led coaching and model correctness checks.
AC-01/AC-05 reviewed: documentation-only change; no runtime evidence added.

Latest editorial review (2026-12-21): removed the delegated-access/organizer-token
sentence from Walkthrough 1 as requested. AC-01/AC-04 reviewed: wording-only
correction; no execution guidance, permissions or setup changed.

Keep detailed evidence privately: AC ID, tested source revision, dataset version,
host/configuration, expected result, observed result, status, date, reviewer and
evidence location. Public records must not expose participant identities, private
resource IDs, credentials, screenshots or internal documents.

Use exact count comparisons and independent CHF totals rounded to two decimals;
record date/filter selections and unsupported cases. A successful upload or
accepted deployment request alone does not demonstrate execution, correct
calculations or a working report.

## Decisions and dependencies to carry forward

- **Confirmed direction:** half-day format, CHF scenarios, participant-created
  workspaces, open loading-method exploration, human coach checkpoints, four
  challenges, specification-led second build and organizer-owned cleanup.
- **Portal:** supporting-document publication and navigation remain unresolved
  pending the actual page/URL. Keep participant, coach and organizer audiences separate.
- **VM:** App setup, desktop shortcuts and user-profile readiness are separate
  future validation/setup work; existing CLI/VS Code profile setup is preserved,
  not newly implemented or live-tested by this merge.
- **Permissions:** reconcile approved item types with the loading-method freedom;
  retain the explicitly approved participant capacity-Admin policy on this branch
  and independently assess its broader isolation/disruption implications.
- **Event delivery:** confirm available models, entitlements, cohort size, pacing,
  costs and retention for the event. English remains the proposed language.
- **Integration:** the 16 selected reviewed Markdown files are in the repository;
  this merge brings them to the portal's configured branch without changing the
  portal. Target merge commit and push confirmation remain pending in this
  pre-commit record; refresh/import success must be observed separately.
  Update publication/staging references and integrity records only through separately
  authorized work after the revision is known. Existing VM source pins are unchanged.
  Do not assume repository integration updates imported portal or deployed VM content.
