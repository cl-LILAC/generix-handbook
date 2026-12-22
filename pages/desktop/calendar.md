---
id: calendar
title: "An appointment and a daily note"
label: "Calendar"
precis: "Read a day, make an appointment and find out why the note can disagree with the agenda."
type: task
reader: both
status: draft
part: apps
order: 80
covers:
  - cmd:edit-source
  - presentation:calendar-store
  - presentation:world-clock-zone
  - presentation:calendar-date
  - presentation:calendar-event
  - setting:calendar-world-clocks
  - setting:calendar-mirrors
  - setting:calendar-mirror-ca-cert
  - sym:world-clocks-refresh
  - app:calendar
  - cmd:open-calendar
  - sym:calendar-app-refresh
  - sym:ensure-daily-note
  - sym:backend-load-events
  - sym:backend-delete-event
  - sym:backend-delete-series
  - sym:ics-datetime-to-local
  - sym:sync-calendar-mirrors
  - sym:calendar-event
  - file:generix/apps/calendar/calendar.lisp
  - file:generix/apps/calendar/ics.lisp
  - file:generix/apps/calendar/mirrors.lisp
requires: []
verified: "2026-12-18 generix@83b63cc"
---

# An appointment and a daily note

Put a meeting on Tuesday. Open Tuesday's daily note, then add a second meeting. The agenda can show two meetings while the note still shows one. Both files have saved correctly.

## Read a day {#agenda}

Click the clock to open {app:calendar} from closed. To return to an existing window use `>open-calendar` in [[first-steps#commands|Meta-Run]]. Clicking the clock again can close it even on another Activity. Click a square in the month. Use Left or Right for a day, Up or Down for a week, and `t` for today. Click an event to read its details. **Inspect** shows the selected {presentation:calendar-event}. Compare two occurrences of a repeating meeting. Look for the same UID with different dates. On a day with no event selected, **Inspect** shows a {presentation:calendar-date} with the daily note path and whether the file exists. You can check before creating anything.

The world clocks use configured offsets in minutes. A city label alone doesn't track daylight saving changes.

## Add something to the agenda

**Using imported calendars?** Back them up before editing. The local backend understands a subset of recurrence rules. Editing one event can rewrite that event's fields. For example, the importer can display an approximate date for a meeting on the last Tuesday of every month. The local writer refuses to skip or delete that series because it cannot represent the rule. Use the originating calendar for such edits.

Choose **+ New Event** or press `c` with the grid focused. The composer starts at 09:00–10:00. Type a title. Give both times in 24-hour `HH:MM` on the same day, or clear **Start** for an all-day event. Check the selected day and the end time. The composer uses the selected day at save time and can accept an end before the start. **Cancel** or Escape discards the draft. **Save Event** writes to the local `personal.ics` file. Return in the title or notes field can save immediately. Use **Reload .ics** or `r` after changing a calendar file elsewhere.

## Skip one meeting {#skip}

Select a repeating event. Press `d` or Delete, or choose **Skip once**. Before confirming, check the occurrence's start date and the calendar filename. For a meeting that spans midnight, the start can be yesterday. **Delete series** is a separate action for all occurrences of that event in that calendar. For a single event the button says **Delete**.

If the selection or file changes before you confirm, reload and check the row again. An identically named event can belong to another file. Skipping one meeting won't update an existing daily note.

## Mirror a remote calendar {#mirrors}

You can subscribe to one or more read-only remote `.ics` feeds with {setting:calendar-mirrors}. Each entry names a short identifier, an HTTP or HTTPS URL, an optional display name, an optional path to a `0600` bearer-token file, an optional CA certificate path (or {setting:calendar-mirror-ca-cert} globally), and a poll interval in seconds.

Mirrored feeds are fetched asynchronously in the background using conditional `ETag` headers and written atomically into `mirrors/<id>.ics` under your calendar directory. If the host is offline, Calendar keeps showing the last cached snapshot and notes the cached state in the status strip. Press `r` or click **Reload .ics** to reload local files and trigger a fresh mirror sync.

Mirrored events are strictly read-only. Selecting one hides the delete buttons, pressing `d` refuses cleanly, and new events created with **+ New Event** always write to local `personal.ics`. UTC timestamps (`Z`) in mirrored or imported `.ics` files convert automatically to the host's local time zone, including daylight saving offsets and cross-midnight date shifts.

## Open a daily note {#note}

For the two-meeting experiment choose a day marked `(new)` and use sample data. Check the note directory first if it might be synced. The note can include times, titles and locations from every calendar shown for the day. Choose **Open Daily Note** or press `n`. The first visit creates a Markdown file named for that date, with a copy of the day's agenda and a place for notes. Later visits open the existing file. New events won't replace your writing. To update an existing note, edit its agenda yourself. Reloading calendar files refreshes the Calendar window only.

## Under the hood

Before hunting through directories, ask the Listener which paths this image uses. Paste this one-line form and read the `=>` status. It computes paths without creating a file.

```lisp
(list (generix.calendar:resolve-calendar-directory) (generix.calendar:daily-note-path (generix.ui:make-calendar-date 2028 2 29)))
```

{sym:resolve-calendar-directory} checks the directory override, then {setting:calendar-directory}. With neither set it takes `generix/calendars/` under `XDG_DATA_HOME`, falling back to `~/.local/share/generix/calendars/`. Daily notes have a separate override and {setting:calendar-daily-notes-dir}. The stock default ends in `Documents/SilverBulletAiMemory/Daily/` under your home directory.

Follow {sym:calendar-app-save-composer-event}. It reads the selected date and the entry fields, builds an event, asks the backend to save it, then rebuilds the agenda. For an all-day event on February 29 the stored end date is March 1, the first day outside the event. A visible row is an occurrence. {sym:expand-event-occurrences} can produce several of them with one identifier. For UTC timestamps, {sym:ics-datetime-to-local} converts to local display time while preserving the original UTC fields on the event for lossless `.ics` round-trips and `EXDATE` matching.

Mirror fetching lives in {file:generix/apps/calendar/mirrors.lisp|mirrors.lisp}. {sym:sync-calendar-mirrors} runs bounded `curl` workers via `generix.async` with URLs, bearer tokens and `If-None-Match` headers piped over stdin (`--config -`) so credentials never appear in process arguments or presentations. Results arrive on a lock-free channel drained at 0 B idle cost by the session poller.

### When is it tomorrow? {#clocks}

Compare the local clock with the small clocks in Calendar. Pick a city with a different date. Why does its row have a day marker while your agenda stays on the same day? Try the following in the Listener. The input is February 29, 2028 at 16:00 UTC. The second argument is minutes east of UTC.

```lisp
(multiple-value-list (generix.calendar::%format-time-in-offset (encode-universal-time 0 0 16 29 2 2028 0) 540))
```

At 540 minutes east, Tokyo reads `("01:00" "2028-03-01")`. Try `-480` for `("08:00" "2028-02-29")`. {sym:world-clocks-refresh} caches a set of strings for the minute and compares each date with the desktop's local date to add `+1d` or `-1d`.

There is a trap in the name of a clock. {setting:calendar-world-clocks} supplies labels and fixed offsets. Each {presentation:world-clock-zone} pairs a name with an offset. The stock **London** entry uses zero year round and **Pacific** uses −480. Neither label loads a city's daylight saving rules. Check the offset before scheduling a summer call. A change to those rows affects the display. It doesn't move the stored meeting.

## System design

There are three owners here. The window owns the selected day. Inspecting its local backend from Lisp gives a {presentation:calendar-store} with the calendar directory, loaded event count and read-only flag. The local implementation of {sym:calendar-backend-protocol} owns an event cache and reads and rewrites calendar files. {sym:ensure-daily-note} writes a separate document only when the path is missing. Imagine a sync client delivers today's note as Calendar finishes writing its template. Checking for the file first would leave a gap. Calendar closes its temporary file, then tries to create the daily name as a hard link to it. If that name is already taken by a note, the existing note wins and Calendar removes its temporary name. This needs a directory on a filesystem that supports hard links.

The default opener then invokes {cmd:edit-source}. Editing the note has no route back into the event cache.

Try a prediction with two calendars. In `personal.ics` a daily meeting starts at 09:00 on February 29, 2028 and repeats once on March 1. A different calendar has a copy with the same UID. Skip **March 1**. How many copies should you see on February 29? Both. The personal file still contains its repeating event and a line like `EXDATE:20280301T090000`. The other file hasn't changed. The exception excludes a start from the original schedule. It doesn't make the schedule run an extra day.

Trace {sym:backend-delete-event} in {file:generix/apps/calendar/ics.lisp|ics.lisp}. It receives a {sym:calendar-event} with its source file, UID, original file contents and the start of the selected occurrence. Look for `event-occurrence-start` on the class. The backend checks the source before inserting an exception in the selected event. {sym:backend-delete-series} removes that event block instead. Both preserve the surrounding calendar text. The old shorthand taking a UID alone only works for a unique, nonrepeating event.

In `tests/desk-calendar.lisp` we try to delete the series using the **old** March 1 row. That request fails because the exception changed its source. Fetch a fresh row for February 29 and the explicit series operation succeeds. The copy in the shared file and the original daily note survive.

## See also

[[inside-generix#owner|Open a specific date from Lisp]] · [[ownership#identity|Identity and scope]]
