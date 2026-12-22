# Participant VM and Copilot readiness

Before Challenge 1, **connect to your prepared VM**, then complete the checks
below inside that VM. You verify the environment; the organizer installs/pins
tools, prepares the supported Copilot host configurations,
checks licensing/permissions and pilots the journey beforehand. Do not repair
missing packages, change tenant settings or update the event image yourself.

## Check your files and tools

- Connect to your private VM through the Azure portal's **Connect > Bastion**
  page using the VM credentials provided by the lab platform. A public VM IP or
  personal RDP source-range registration is not required.
- Once you are on the VM, choose **VS Code with GitHub Copilot**, **GitHub Copilot
  CLI** or the **GitHub Copilot App**. Open `C:\MicroHack\student` as your exercise
  folder in the chosen application, or start Copilot CLI from that folder.
  Both scenario CSV folders, `manifest.json`, `dictionary.md` and generator scripts
  must be under `datasets`; business/design briefs are under `briefs` on the VM.
  The platform's Student download instead keeps supporting briefs under `resources`.
- From that exercise folder, run `python datasets\generate-data.py --validate`.
  This reads and verifies both scenarios without changing files. Stop and ask the
  coach if files are absent or validation fails; do not regenerate over bad inputs.

## Open your Copilot tool and get ready

On the VM desktop, use the shortcut for the tool you would like to work with:

- **VS Code:** work with Copilot alongside your exercise files. Select **Agent**
  mode in Copilot Chat.
- **GitHub Copilot CLI:** work with Copilot through a conversation in a terminal.
- **GitHub Copilot App:** work with Copilot in a dedicated desktop application.

You only need to choose one. Sign in with your approved GitHub account, select a
model recommended by your coach, and make sure your conversation is working with
`C:\MicroHack\student`.

Ask GitHub Copilot to check whether the Fabric skills needed for this lab are
available in your chosen tool and explain what they enable it to do. If the check
passes, you are ready for the next step; there is no additional initialization
script to run. If skills are missing or cannot be verified, ask your coach for
help rather than changing the setup yourself.

When prompted to connect to Fabric or Power BI, sign in with your assigned lab
identity. Never paste passwords or access tokens into a conversation. Ask your
coach for help if sign-in or access does not work.

Read the [banking](banking-business-brief.md) or
[insurance](insurance-business-brief.md) brief and the
[dictionary](../datasets/dictionary.md). Workspace creation begins in Challenge 1;
it is not a preflight task. Manual Fabric experimentation is permitted within
the same approved scope. Stop for unresolved readiness failures.
