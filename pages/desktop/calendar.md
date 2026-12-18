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
  - app:calendar
  - cmd:open-calendar
  - sym:calendar-app-refresh
  - sym:ensure-daily-note
  - sym:backend-load-events
  - sym:backend-delete-event
  - file:generix/apps/calendar/calendar.lisp
  - file:generix/apps/calendar/ics.lisp
requires: []
verified: "2026-12-17 generix@12362c3"
---

# An appointment and a daily note

Put a meeting on Tuesday. Open Tuesday's daily note, then add a second meeting. The agenda can show two meetings while the note still shows one. Both files have saved correctly.

## Read a day {#agenda}

Click the clock to open {app:calendar} from closed. To find an existing window use `#Calendar` in [[first-steps#find|Meta-Run]]. Clicking the clock again can close it even on another Activity. Click a square in the month. Use Left or Right for a day, Up or Down for a week, and `t` for today. Click an event to read its details. **Inspect** shows the selected event, or the date if there is no event selected. The world clocks use configured offsets in minutes. A city label alone doesn't track daylight saving changes.

## Add something to the agenda

**Using imported calendars?** Try edits in an empty directory or on a backup. Saving rewrites `personal.ics`. Deleting can rewrite other calendars. Details the reader and writer don't preserve, including attendee lists and recurrence exceptions, can be lost.

Choose **+ New Event** or press `c` with the grid focused. The composer starts at 09:00–10:00. Type a title. Give both times in 24-hour `HH:MM` on the same day, or clear **Start** for an all-day event. Check the selected day and the end time. The composer uses the selected day at save time and can accept an end before the start. **Cancel** or Escape discards the draft. **Save Event** writes to the local `personal.ics` file. Return in the title or notes field can save immediately. Use **Reload .ics** or `r` after changing a calendar file elsewhere.

**Delete Event** asks for confirmation. Be careful with repeating events. The local store removes the event's identifier from every calendar file it finds in that directory. Deleting Tuesday's occurrence can remove the series. Cancel if you only want to skip one date.

## Open a daily note {#note}

For the two-meeting experiment choose a day marked `(new)` and use sample data. Check the note directory first if it might be synced. The note can include times, titles and locations from every calendar shown for the day. Choose **Open Daily Note** or press `n`. The first visit creates a Markdown file named for that date, with a copy of the day's agenda and a place for notes. Later visits open the existing file. New events won't replace your writing. To update an existing note, edit its agenda yourself. Reloading calendar files refreshes the Calendar window only.

## Under the hood

Before hunting through directories, ask the Listener which paths this image uses. Paste this one-line form and read the `=>` status. It computes paths without creating a file.

```lisp
(list (generix.calendar:resolve-calendar-directory) (generix.calendar:daily-note-path (generix.ui:make-calendar-date 2028 2 29)))
```

{sym:resolve-calendar-directory} checks the directory override, then {setting:calendar-directory}. With neither set it takes `generix/calendars/` under `XDG_DATA_HOME`, falling back to `~/.local/share/generix/calendars/`. Daily notes have a separate override and {setting:calendar-daily-notes-dir}. The stock default ends in `Documents/SilverBulletAiMemory/Daily/` under your home directory.

Follow {sym:calendar-app-save-composer-event}. It reads the selected date and the entry fields, builds an event, asks the backend to save it, then rebuilds the agenda. For an all-day event on February 29 the stored end date is March 1, the first day outside the event. A visible row is an occurrence. {sym:expand-event-occurrences} can produce several of them with one identifier.

## System design

There are three owners here. The window owns the selected day. The local implementation of {sym:calendar-backend-protocol} owns an event cache and reads and rewrites calendar files. {sym:ensure-daily-note} writes a separate document only when the path is missing. The default opener then invokes {cmd:edit-source}. Editing the note has no route back into the event cache.

That separation explains the two-meeting puzzle. It also points to a design problem. The delete operation accepts a UID, while an agenda selection can mean a particular occurrence in a particular calendar. To support “delete this Tuesday,” start with the operation in {file:generix/apps/calendar/ics.lisp|ics.lisp}. A more specific button in the window alone can't express the request to this backend.

## See also

[[inside-generix#owner|Open a specific date from Lisp]] · [[ownership#identity|Identity and scope]]
