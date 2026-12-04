![Azure Local Checklist](img/azure-local-checklist.jpg)

# AzureLocal-Checklist

AzureLocal-Checklist is an interactive project checklist for Azure Local (formerly Azure Stack HCI). It lists the dependencies and prerequisites that come up in an Azure Local project: what each team has to decide, order, configure or verify before, during and after the deployment. You describe the project once, and the checklist shows only the items that apply to it. Then you track status, owners, due dates and notes per item and export the result to CSV or PDF.

The checklist is a single self-contained HTML file in the `Checklist` directory. It is also available for interactive use on my blog: [Azure Local Checklist](https://schmitt-nieto.com/azurelocal-checklist/).

---

## What it covers

617 items in 15 categories, each with a priority, a phase, an owner and links to its sources, mostly Microsoft Learn. 601 of them list the items they depend on, and 165 list the steps that get them done and a definition of done. The content was checked against the Microsoft Learn documentation for Azure Local 2611 (December 2026), plus the AKS enabled by Azure Arc and Azure Virtual Desktop pages for those workloads.

| Category | Items | Examples |
|----------|------:|----------|
| Inventory and sizing | 38 | Discovery with the Azure Catalyst Collector or appliance, RVTools and HVTools, sizing in the ODIN Sizer, current network, identity, licensing and tools, existing clusters before an upgrade |
| Project and governance | 19 | Owners per domain, Microsoft 365 Local partner engagement, capacity model, deployment type decision, N-6 support window, lab rehearsal, architecture sign-off |
| Licensing and billing | 26 | Host fee tiers, Azure Hybrid Benefit, OEM license, Windows Server guest licensing, ESUs, the 60-day trial |
| Azure subscription and permissions | 28 | Region, resource providers, Arc onboarding and deployment roles, Key Vault, cloud witness storage account |
| Hardware and facilities | 75 | Catalog hardware, bill of materials, delivery and racking, TPM 2.0 and Secure Boot, drives, RDMA NICs, SAN arrays and HBAs, GPUs |
| Physical network | 51 | 802.1Q, PFC and ETS, LLDP TLVs, MTU, switchless cabling, rack aware latency (S2D and SAN), leaf-spine, iSCSI and FC fabrics |
| Host networking and IP plan | 39 | Network ATC intents, storage VLANs, the management IP pool, reserved Kubernetes ranges, DNS, SDN |
| Outbound connectivity | 36 | Firewall allow list, no TLS inspection, proxy bypass list, Arc gateway, private endpoints, private path |
| Identity | 31 | AD preparation with the OU and LCM user, local identity with Key Vault, AD FS for disconnected operations |
| Security and compliance | 37 | Security defaults, Application Control, BitLocker keys, Secure Boot certificates, PKI, Defender, SIEM |
| OS install and machine preparation | 39 | OS image and version, machine symmetry, SBE staging, NTP, Environment Checker, Arc registration, OS upgrade of existing clusters |
| Deployment | 40 | Validation, settings that can't change later, ARM templates, rack aware and disaggregated specifics, solution upgrade |
| Post-deployment and handover | 17 | Resource checks, failure and security tests, acceptance, support handover, project closeout |
| Workloads | 86 | Azure Local VMs, AKS, Azure Virtual Desktop and its management tools, SQL Server, GPUs, IoT Operations, Foundry Local, migration with Azure Catalyst |
| Operations | 55 | Update process, Solution Builder Extension, health alerts, Azure Local LENS workbook, backup and DR, runbooks, operator training, Well-Architected assessment |

Priorities:

- **Blocker**: the deployment fails or the configuration is unsupported without it.
- **Required**: needed for a supported production setup, but it doesn't stop the deployment.
- **Recommended**: Microsoft guidance or good field practice.

---

## How it works

The page has four steps.

1. **Project**: project name, customer or site, author, Azure region, target version and go-live date. They appear on the PDF report.
2. **Scope**: the choices that decide which project you are running. The deployment type and the starting point change it the most:
   - **Deployment type**: hyperconverged, rack aware cluster, hyperconverged with external SAN, disaggregated, disconnected operations, multi-rack, small form factor or Microsoft 365 Local
   - **Starting point**: a new platform, a new platform with migration (Azure Catalyst, formerly Azure Migrate) or an in-place upgrade of an existing Azure Stack HCI 22H2 or 23H2 cluster (hyperconverged only). For a migration you also pick the **current platform**: VMware vSphere, Hyper-V, physical servers or mixed sources
   - **Machines** (1, 2, 3 or more), **storage network** (switched or switchless), **identity** (Active Directory or local identity with Key Vault) and **outbound traffic** (direct or through a proxy). An upgrade always uses Active Directory, because the solution upgrade needs an AD lifecycle manager account
   - **Options**: Arc gateway, private endpoints, ARM template deployment, simplified machine provisioning, SDN, GPUs and confidential VMs
   - **Workloads**: Azure Local VMs, AKS enabled by Azure Arc, Azure Virtual Desktop, SQL Server, Azure IoT Operations and Foundry Local

   Only the choices that have items for the deployment type are offered. With the defaults, a new hyperconverged platform has 293 items, a migration from VMware 323 and an in-place upgrade 202.
3. **Status**: an overview of every item in scope.
   - The progress in percent, plus tiles for open blockers, blocked, ready to start, waiting on others and overdue. A tile filters the checklist to those items.
   - One bar that splits the items into done, in progress, planned, not started and blocked, with a legend and the counts.
   - A breakdown by category, owner, phase or priority. Each row shows a small bar and the done, blocked and not started counts. A row filters the checklist.
4. **Checklist**: the items in scope in one collapsible section per category, each with its own progress bar. Tick an item when it's done, or set the status (Open, In progress, Done, Blocked or Not applicable). Open an item for its details, the steps, the definition of done, its dependencies, the sources, an owner or assignee, a due date and notes.

**Phases**: inventory, plan, prepare, deploy and operate. Inventory comes first and has its own category, "Inventory and sizing": what runs today, what it needs and how big the new platform has to be. The Azure Catalyst Collector or appliance, RVTools and HVTools exports feed the [ODIN Sizer](https://azure.github.io/odinforazurelocal/sizer/), and the [Azure Local Calculator](https://schmitt-nieto.com/azurelocal-calculator/) cross-checks the result. For an upgrade the inventory covers the existing clusters instead.

**Dependencies**: each item lists the items that have to be done before it. An item shows "Waiting on N" while any of them is open, and "Ready to start" lists the open items whose dependencies are done or not applicable. A dependency on an item outside the scope is ignored, so every scope gets its own chain. "Depends on" and "Needed for" in the item details link to the other items.

**Order**: the switch above the list shows the items "In sequence" (the default) or "By category". In sequence groups them by phase, with each item after the items it depends on, whatever their category, so you can work from the top down. Each row then shows its category. By category groups them by category, and inside each category by phase and dependencies. The PDF export follows the chosen order, and the choice is saved with the project.

Open items are split in two for the overview: **planned** items have an assignee, a due date or notes, and **not started** items have none of them yet. An item is **overdue** when its due date has passed and it isn't done or not applicable. Not applicable items don't count toward the progress.

A slim progress line stays at the top while you scroll, with the progress, done, blocked, open blockers, ready to start and overdue counts.

**Filters**: search the title, detail, steps, dependencies, ID, assignee and notes. Filter by category, phase, owner, priority and status (including not started, planned, open blockers, ready to start, waiting on other items, overdue and due in 14 days), or hide the items that are done or not applicable. "Show items outside the scope" shows every item, with the ones that don't apply dimmed, which helps while the scope is still open.

**Your own items**: add project-specific items with a title, detail, category, phase, owner and priority. They always apply and are saved with the project.

**Saving**: everything is saved in the local storage of the browser as you type. Nothing is sent anywhere. The "Project" menu saves the project as a JSON file, so you can keep a copy, move it to another browser or share it with the team, and opens it again. It also resets everything.

Multi-rack, small form factor and Microsoft 365 Local have their own deployment flows, so they get their own items plus the project and inventory items. They don't get the hyperconverged ones. Microsoft 365 Local runs Exchange Server, SharePoint Server and Skype for Business Server on dedicated Azure Local instances of a reference architecture, on an Azure Local Premier Solution, and a certified Microsoft 365 Local partner deploys it. Its items cover the partner engagement, the connectivity mode, the sizing, the hardware, the security review, the procurement and the acceptance.

---

## Exports

Both exports contain the items that match the current filters, so you can send the network team only the network items, for example. The buttons show how many items that is.

- **CSV**: one row per item with ID, category, phase, priority, owner, status, state (planned or not started for open items), assignee, due date, overdue flag, title, detail, steps, definition of done, depends on, waiting on, notes, preview flag, scope flag and sources. Steps are joined with ` | `. The file is UTF-8 with a byte order mark so Excel reads it correctly. The separator defaults to a semicolon when the browser locale uses a decimal comma (for example `de-DE`) and to a comma otherwise. You can change it under "Export options".
- **PDF**: an A4 report. The first page shows the project, the progress, the key figures, the scope and a status overview with the status bar and a row per category. A "Needs attention" table lists blocked and overdue items with their notes. Then each category, or each phase in sequence order, lists its items with a tick box, status, priority, phase, owner, assignee, due date, prerequisites and notes, plus the details, steps, definition of done and source links. Under "Export options" you can leave out the status overview and the attention table, or the item details for a compact list. The footer carries the project name and page numbers. The export opens the print dialog of the browser: choose "Save as PDF" as the printer and turn off "Headers and footers". The file name is `azure-local-checklist-<customer>-<project>-<date>`.

---

## Embedding in a Jekyll site

`Checklist/azurelocal-checklist.html` is built to be pasted into a page or used as an include as it is:

- Styles are scoped to `#alcl-root` and every element ID starts with `alcl-`, so the checklist neither styles the page around it nor gets styled by it.
- The file is wrapped in `<!-- {% raw %} -->` and `<!-- {% endraw %} -->`. Liquid sees the raw tags, and a browser that opens the file directly sees two empty HTML comments.
- Light and dark mode follow the `data-theme` attribute on the root element and fall back to `prefers-color-scheme`, as in the [Azure Local Calculator](https://github.com/schmittnieto/AzureLocal-Calculator).
- The layout uses container queries, so it adapts to the width of its container rather than the window.

The local storage key is `azureLocalChecklist.v1`, per site origin.

---

## Building and updating the content

The item data and the page are kept apart, so content changes are easy to review:

| File | Purpose |
|------|---------|
| `src/checklist-items.json` | Categories, labels and every checklist item |
| `src/checklist.template.html` | Page markup, styles and script, with a `__ALCL_DATA__` placeholder |
| `Build-Checklist.ps1` | Validates the items and writes `Checklist/azurelocal-checklist.html` |

```powershell
.\Build-Checklist.ps1                # validate and build
.\Build-Checklist.ps1 -ValidateOnly  # validate only
```

The script runs in Windows PowerShell 5.1 and PowerShell 7. It fails on duplicate IDs, unknown categories, phases, priorities, owners or scope values, missing or non-HTTPS sources, Microsoft Learn links without the MVP tracking ID, empty steps, dependencies on unknown items or on a later phase, dependency cycles and en or em dashes. Don't edit `Checklist/azurelocal-checklist.html` by hand. It is generated.

### Item schema

```json
{
  "id": "PNET-022",
  "cat": "physnet",
  "phase": "plan",
  "sev": "blocker",
  "owner": "network",
  "title": "Keep round-trip latency between rack aware zones at 1 ms or less",
  "detail": "Synchronous S2D replication between the two racks or rooms needs 1 ms or less round-trip latency for RDMA traffic.",
  "when": { "deploy": ["rack"] },
  "src": ["https://learn.microsoft.com/en-us/azure/azure-local/concepts/rack-aware-cluster-requirements?wt.mc_id=MVP_579217"]
}
```

| Field | Values |
|-------|--------|
| `id` | Category prefix and three digits. IDs are never reused, because saved projects refer to them |
| `cat` | `inventory`, `project`, `licensing`, `azure`, `hardware`, `physnet`, `hostnet`, `outbound`, `identity`, `security`, `nodeprep`, `deploy`, `postdeploy`, `workloads`, `operations` |
| `phase` | `inventory`, `plan`, `prepare`, `deploy`, `operate` |
| `sev` | `blocker`, `required`, `recommended` |
| `owner` | `pm`, `azure`, `network`, `identity`, `security`, `hardware`, `ops`, `licensing`, `facilities` |
| `steps` | Ordered list of the steps that get the item done (optional) |
| `dod` | Definition of done: what has to be true to tick the item (optional) |
| `after` | IDs of the items that have to be done first (optional). Only direct prerequisites, no later phase, no cycles |
| `src` | HTTPS links to the sources. Links to Microsoft Learn and other eligible Microsoft hosts carry the query parameter `wt.mc_id=MVP_579217`, placed before any `#` anchor |
| `preview` | `true` when the feature is in preview (optional) |
| `when` | When the item applies (optional, see below) |
| `unless` | When the item doesn't apply, same keys as `when` (optional) |

Scope keys for `when` and `unless`. In `when` the keys are combined with AND and the values of one key with OR. In `unless` each key excludes the item on its own:

| Key | Values |
|-----|--------|
| `deploy` | `hci`, `rack`, `san`, `disagg`, `disc`, `multirack`, `sff`, `m365` |
| `start` | `new`, `migrate`, `upgrade` |
| `source` | `vmware`, `hyperv`, `physical` (only with `start` `migrate`; "mixed sources" matches every value) |
| `nodes` | `1`, `2`, `3plus` |
| `storagenet` | `switched`, `switchless` |
| `identity` | `ad`, `local` |
| `outbound` | `direct`, `proxy` |
| `flags` | `arcgw`, `pe`, `privpath` (Arc gateway private path with Azure Firewall explicit proxy), `sdn`, `smp`, `arm`, `gpu`, `cvm` |
| `wl` | `arcvm`, `aks`, `avd`, `sql`, `aio`, `foundry` |

An item without `deploy` applies to hyperconverged, rack aware, external SAN, disaggregated and disconnected operations. Project and inventory items apply to every type. A choice that doesn't exist for the deployment type has the value `na`: disconnected operations always starts as `new`, multi-rack, small form factor and Microsoft 365 Local have no starting point, and `source` is only set for a migration.

---

## Repository structure

```
AzureLocal-Checklist/
├── Checklist/
│   └── azurelocal-checklist.html    # generated, self-contained, embeddable
├── img/
│   └── azure-local-checklist.jpg    # README banner and social preview
├── src/
│   ├── checklist-items.json         # item data
│   └── checklist.template.html      # page template
├── Build-Checklist.ps1              # validate and build
├── README.md
└── LICENSE
```

---

## Related

- [Azure Local Calculator](https://github.com/schmittnieto/AzureLocal-Calculator): compute, storage and cost sizing for the same deployment types
- [ODIN for Azure Local](https://azure.github.io/odinforazurelocal/): deployment designer and sizer
- [Awesome Azure Local](https://github.com/schmittnieto/awesome-azure-local): curated resources

---

## Contributors

- **Cristian Schmitt Nieto**
  Creator of the checklist and the code. [LinkedIn](https://www.linkedin.com/in/cristian-schmitt-nieto/)

Corrections and new items are welcome as issues or pull requests. Please add the Microsoft Learn source for each change.

---

## Disclaimer

- **Unofficial:**
  This checklist is provided for your reference only and is not official Microsoft documentation or software.

- **No Endorsement:**
  It does not represent an endorsement or final approval of any specific architecture or design.

- **Provided "AS IS":**
  The checklist is offered "AS IS" without any warranties, either express or implied, including warranties of merchantability or fitness for a particular purpose.

- **No Standard Support:**
  This checklist is not supported under any Microsoft standard support program or service.

- **Check the Sources:**
  Azure Local changes with every release. Check the linked Microsoft Learn pages before you sign off an item.

- **Limitation of Liability:**
  In no event shall Microsoft, its authors or anyone involved in its creation, production or delivery be liable for any damages (including loss of business profits, business interruptions or other financial losses) arising from the use or inability to use this checklist.
