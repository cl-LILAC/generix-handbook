---
id: switchyard
title: "Cedar is available. Who has it?"
label: "Switchyard Desk"
precis: "Read a host observation, a compute offer and a lease without mistaking one for another."
type: task
reader: both
status: draft
part: agents
order: 45
covers:
  - app:switchyard-desk
  - cmd:open-switchyard-desk
  - sym:lease-state
  - sym:publish-badge
  - sym:refresh-switchyard
  - sym:fetch-topic
  - sym:decode-row
  - sym:poll-switchyard
  - sym:publish-row
  - sym:fleet-rows
  - sym:make-switchyard-workbench-view
  - sym:switchyard-workbench-badge
  - file:generix/apps/switchyard/switchyard-app.lisp
  - file:generix/lisp/session-workspace.lisp
  - file:generix/apps/side2/side2-ui-ext.lisp
  - presentation:sy-host
  - presentation:sy-lease
  - presentation:sy-artifact
  - presentation:sy-drop
  - cmd:open-switchyard-artifact
  - cmd:open-switchyard-drop
  - cmd:send-to-switchyard-drop
  - cmd:save-switchyard-drop
  - cmd:copy-switchyard-drop
  - cmd:delete-switchyard-drop
  - cmd:open-switchyard
  - presentation:sy-job
  - sym:switchyard-package-version
  - sym:switchyard-package-self-check
requires: []
verified: "2026-12-18 generix@83b63cc"
---

# Cedar is available. Who has it?

You want to check an image on a shared workstation called Cedar. Its terminal in SIDE2 stopped updating. Switchyard Desk shows a **fresh** host with **Available** beside it in the compute pool. The Front Panel shows **1 alert**. Should you reconnect, start the check or wait?

Keep your hands off the remote terminal for this exercise. The records below are invented. You can solve the problem on paper.

## Find the right window {#where}

On a desktop configured for Switchyard, a left click on **LEASES** on the [[front-panel|Front Panel]] opens {app:switchyard-desk}. The other route is {key:open-meta-run}, then `>open-switchyard-desk` and Return. The command {cmd:open-switchyard-desk} delegates to {cmd:open-switchyard}, the same command as the panel click. Each invocation can create another window and start Switchyard queries. Only open it where those reads are appropriate.

If your window has **HOSTS**, **+HOST** and controls for connecting peers, you’re looking at [[fleet|SIDE2 Fleet]]. It describes the route from your desktop through a hub to the daemon serving a terminal. A working route can lead to a machine someone else has reserved. A broken route can lead to a healthy machine.

In the [[inside-generix#practice|practice desktop]] the panel and Desk deliberately report **Offline**. Refresh uses the same offline source. Follow the sample below without contacting the real service.

Switchyard Desk has a **Filter**, a **Refresh** button and five tabs (**Hosts & Fleet**, **Leases**, **Compute Pool**, **Artifacts** and **Drop**). Start by reading the line at the bottom. **Read-only fleet snapshot** is a report on the reads. It gives no age guarantee for the individual observations.

## Investigate Cedar {#cedar}

Here are the visible columns on **Hosts & Fleet**.

```text
Device    Type      Host / Model   Status
Cedar     Host      cedar-lab      fresh
Ash       Host      ash            verified
Pocket    Android   Slate          Online
```

The three words in the last column answer three questions. Cedar has a fleet observation whose freshness was supplied as `fresh`. Ash has a registry verification state and no matching fleet observation in this sample. Pocket has a connection flag from the Android inventory. You can click a row to inspect the object and see which sections supplied its details. Even **Online** leaves the lease question open.

1. Enter `LaB` in **Filter**. Cedar remains visible because the filter matches part of `cedar-lab`, ignoring case. On **Compute Pool** the matching row reads `cedar-lab   12   4096   Available`. The headings give the units, CPU threads and usable MiB. The last cell reports that the compute feed marked the host eligible.
2. Switch to **Leases**. The table is empty. Before drawing a conclusion, look at the filter. It applies to every tab and searches displayed cells. A lease might use **Cedar** with no mention of **lab**.
3. Clear the filter. Read **Device**, **State**, **Owner** and **Scope** together.

```text
Cedar     Held      Team Blue    Image check
Pocket    Suspect   Team Red     Display test
```

**Wait.** Team Blue already has Cedar for an image check. Even a matching scope doesn’t make this your lease. Coordinate with the holder to learn whether the original check ran and whether there’s a result to review. For any later access, use the normal Switchyard lease procedure for the intended device and scope. This window offers no acquire or release action. Leave someone else’s lease alone.

The one alert belongs to Pocket. **Suspect** warrants checking whether work is still running. **Blocked** also needs operator attention. Neither is a reason to clear a reservation and retry. The panel gives alerts priority over ordinary holds. It can show **1 alert** while another device is held.

### A second look changes the answer {#offline}

Imagine the next refresh fails to read the lease ledger. You still see Team Blue’s row. Now the panel says **Offline** and the status line says **Unavailable: leases. Showing last received data.**

You have evidence that Team Blue held Cedar earlier. You can no longer tell who holds it now. **Offline** here describes a failed ledger read. Cedar may still be responding. Treat the device as unavailable to you until you can establish the current reservation through the authority. If access to the configured service is expected, **Refresh** requests another read. Check for the error to clear and compare the device and owner again.

A successful response containing an empty ledger clears those rows and the panel says **0 held**. That means zero reported holds in that response. Another user can acquire a lease between the read and your next action. Even this result grants no access.

## Under the hood

### Read the badge like a program {#badge}

Look up {sym:lease-state} in {file:generix/apps/switchyard/switchyard-app.lisp}. It checks for a blocked record first, then for a suspect flag on the current lease, then uses the ledger’s state. Predict the result of this one-line experiment in the Presentation Listener. It parses a literal and never invokes the Switchyard client.

```lisp
(generix.switchyard-app::lease-state (generix.json:parse-json "{\"state\":\"held\",\"current\":{\"suspect\":true},\"blocked\":{}}"))
```

Expect `"Blocked"`. Removing the `blocked` field gives `"Suspect"`. That explains Pocket’s display even though its underlying state says `held`. Follow {sym:publish-badge} next. It counts **Blocked** and **Suspect** rows together. With no alerts it shows the **Held** count. A lease feed error takes precedence over both counts. Filtering the view never changes the badge.

### Follow one reply into two tables {#identity}

The standalone app requests seven feeds. They cover the ledger, host registry, fleet observations, Android devices, compute hosts, artifact listings and the Switchyard Drop shelf. {sym:refresh-switchyard} starts a worker. Its default source runs a fixed list of Switchyard commands with a six-second timeout per invocation. They run in sequence, so the rows can reflect different instants. Pressing Refresh during a full read can reuse that work.

{sym:fetch-topic} parses each JSON reply. {sym:decode-row} keeps selected fields and a record identity. The worker returns data. The session poller {sym:poll-switchyard} installs successful feeds, records errors for failed ones and updates the open views. This is why a new host observation can sit beside an older lease.

Follow the ID `cedar` into {sym:publish-row}. The key combines the record class with the ID. Registry and fleet rows use `id`, compute uses `host_id`, and all three produce the same {presentation:sy-host} object here. {sym:fleet-rows} can join observations to registry rows by that shared object. The lease uses a different class, {presentation:sy-lease}, and in this example its ID is `hold-7`. The name **Cedar** alone cannot join the lease to the host with certainty. Confirm ambiguous device names before making plans.

## System design

### Two summaries can disagree {#summaries}

In a normal interactive session the Front Panel pollers in {file:generix/lisp/session-workspace.lisp} give the Desk a chance to refresh about once a minute. With no Desk open the periodic request can fetch only leases. With an open Desk it requests the full set. A status line is a better place to start than an individual row, which carries no local time of last successful refresh.

There is a separate Lisp view for embedding, {sym:make-switchyard-workbench-view}. It adds **Jobs** for compute queue tickets. To check whether Team Blue actually queued work, look there for a {presentation:sy-job} and compare **Ticket**, **State**, **Owner** and **Scope** with the expected submission. A matching owner on a lease alone leaves that question open. The standalone window has no **Jobs** tab. The embedded view’s companion {sym:switchyard-workbench-badge} counts alerts and holds together, so our initial records give **2 BUSY**. When the lease feed fails it can fall back to counting fresh fleet observations and report **1 UP**. That can coexist with **Offline** on the Front Panel. The unit changed from reservations and alerts to hosts.

The Handbook fixture in `tests/switchyard.lisp` supplies JSON strings directly, publishes completed replies and checks those exact displays. It also clears the ledger with a successful empty response. Keeping a failed reply distinct from an empty one preserves useful history without falsely announcing that everyone has finished.

### Where read-only ends {#artifacts}

If Team Blue points you to an **Artifacts** entry, you can review its title, project, file and byte count in the listing. For metadata, click **once** on the title without modifiers and use **Inspect**. The **Link** column, a double click or a Control-click can open a browser. **Download** can also hand a URL to the browser. **Copy URL** can place it on the system clipboard. Even the Inspector for a {presentation:sy-artifact} can contain an **OPEN URL** action. That invokes {cmd:open-switchyard-artifact}. Treat links and notes as potentially private. The URL checks on scheme, length and characters cannot establish that a destination is trustworthy.

A listed file alone cannot tell you that Cedar ran the intended test or that it passed. Match the report to the expected run with its owner. If the remaining problem is a frozen terminal, return to [[fleet#status|the two links in SIDE2]]. Resetting the shared peer would change a connection while leaving the reservation question unanswered.

### Transferring files and snippets with Switchyard Drop {#drop}

The **Drop** tab shows active {presentation:sy-drop} items on the shared ephemeral transfer shelf (files and text/URL snippets, expiring after 7 days by default unless pinned). Use {cmd:open-switchyard-drop} to jump straight to that tab.

- **Sending from anywhere:** Invoke {cmd:send-to-switchyard-drop} on a File Browser entry, pathname, Object Shelf item, browser tab, artifact URL, text string, or (with no target) the current system clipboard. Inside the **Drop** tab you can also type a file path or snippet into the Quick Drop bar or press **Drop Clipboard**.
- **Receiving and managing:** Select a {presentation:sy-drop} row to **Save** (`{cmd:save-switchyard-drop}`, streaming with SHA-256 verification into `Downloads/`), **Copy Text** or **Copy URL** (`{cmd:copy-switchyard-drop}`), **Pin / Unpin**, **Delete** (`{cmd:delete-switchyard-drop}`), **Inspect**, or **Open /drop** in the browser. All Drop CLI actions run on a background worker thread so transfers never block the compositor.
- **Live package:** `generix-pkg-switchyard` exposes {sym:switchyard-package-version} and {sym:switchyard-package-self-check} for hot-loadable Tier 2 updates.
