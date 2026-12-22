# Cleanup responsibilities - organizer guide

Cleanup is an organizer responsibility, not a participant exercise. Participants
are not expected to delete workspaces or infrastructure, export files, or run
cleanup scripts. Their closing activity is to reflect on what they learned and
how they could use the same Copilot-assisted approach in their organization.

## Fabric workspaces and data

After the event, follow the approved retention decision for each participant's
workspaces, including the second workspace created in Challenge 4. Arrange removal
of the workspaces and their data, or record an owner and retention period for
anything being kept. Ensure the responsible administrator has the required access;
do not depend on participants remaining available to perform deletion.

Verify the outcome explicitly. Deleting an Azure VM resource group does not
delete Fabric workspaces. Do not assume infrastructure teardown also cleans up
Fabric items or OneLake data.

## Azure resources and capacity

After every participant is finished and retention decisions are resolved, remove
participant VMs, disks and networking before their shared subnets and network.
Then remove shared resources, including Bastion, NAT and public IP resources,
and pause or remove the shared F16 capacity as appropriate.

Deallocating a VM does not delete its disks. Pausing capacity does not remove
stored data or all possible charges. Verify cleanup results and record any
remaining resources, costs, owners and follow-up actions.

## Accounts and event records

Platform and license administrators handle account and seat recovery under their
retention policies. Organizers manage private operational evidence and any
credential exposure under the applicable security policies. Do not promise
participant downloads or exports unless the lab platform and event policy
explicitly permit them.
