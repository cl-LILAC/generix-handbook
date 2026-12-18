---
id: hacker-news
title: "Find one story worth revisiting"
label: "Hacker News"
precis: "Follow a story through search, local filters, a saved snapshot and a changing thread."
type: task
reader: both
status: draft
part: apps
order: 60
covers:
  - presentation:hn-user
  - sym:hn-fetch-user
  - protocol:hn-backend-protocol
  - app:hacker-news
  - cmd:open-hacker-news
  - sym:hn-fetch-feed
  - sym:hn-apply-filters
  - sym:hn-fetch-comments
  - sym:hn-app-clip-notes
  - sym:hn-format-story-markdown
  - presentation:hn-story
  - presentation:hn-comment
  - sym:hn-app-select-story
  - sym:hn-mark-story-read
  - sym:hn-app-open-article
  - file:generix/apps/hacker-news/backends.lisp
  - file:generix/apps/hacker-news/state.lisp
  - file:generix/apps/hacker-news/hacker-news.lisp
requires: []
verified: "2026-12-18 generix@9e4b33b"
---

# Find one story worth revisiting

Suppose you remember a discussion about a Lisp compiler. You want the original article, one good reply and a way to come back tomorrow. Each of those has a different address. The article belongs to its publisher, the reply to a Hacker News discussion and the bookmark to your local reader.

Opening {app:hacker-news} normally starts network requests. Selecting stories can record reading history on disk. For a completely local exercise, skip to the invented stories under [[hacker-news#filter|Under the hood]].

## Narrow the list {#search}

Open {key:open-meta-run}, enter `>open-hacker-news` and press Return. This can bring back an existing window. Check the active feed, search heading and **Boosted** button before interpreting the list.

1. Choose **New** for a recent sample. Try **Top** and **Best** and compare the first few scores. A higher score needn't put a story first. The reader takes a batch from the service and preserves its order through filtering.
2. Click the search field or press `/` outside it. Enter `Lisp compiler` and click **Search**. This sends the query to Algolia. Leave private project names out. Expect a **SEARCH** heading. A feed button can still look selected. The query searches stories across the service. Select a different feed to leave search.
3. Try **Boosted** on the results. Look for **LISP**, **SYS** and **SHOW** badges. On stock rules a story matching both Lisp and compiler gets **LISP** because the first match wins. A zero count can mean that none of the fetched stories matched locally. Turn **Boosted** back off to check.
4. Use `j` and `k` in the stories pane to move down and up. Wait for the discussion to match the title. Use Tab to switch panes. In comments, Space folds or expands a branch and `n` and `p` jump between top-level replies. Return to stories with the left arrow. Escape leaves the search field if it still has focus.

Press `r` for **Refresh**. The list clears during a network request. If your story survives the new results and filters, the reader finds it by ID and fetches its comments again. Watch **COMMENTS** change from **Loading…** to counts. If it asks you to retry, click the story again. The reader limits the discussion it displays. A count of 300 on a story doesn't mean you can reach all 300 replies by unfolding branches.

## Decide what to keep {#save}

Choose a story you haven't saved. With focus outside the search field, press `b`. Look for the star. Switch to **Saved** and find the title again. To undo, select this same story and press `b` once more. This removes its bookmark. Read history remains.

**Saved** starts from local story snapshots. The saved title, score, text and comment count can age. Selecting an entry can still fetch its comments over the network. Even the automatic selection when the list appears can do this. The local file normally lives at `~/.local/share/generix/hn-state.sexp`. It also keeps read IDs and last-seen comment counts.

For a link, lowercase `o` requests the article and uppercase `O` requests the discussion. Check [[nyxt]] first. If the browser bridge is offline, the standard fallback tries to replace the clipboard with the URL and can also ask the desktop to open it via `xdg-open`. The article action marks the story read before attempting the handoff. A status message about opening is only evidence of the request.

Before taking an excerpt, try `i` in the stories pane. Look for a {presentation:hn-story} in the Inspector. Go back, pick a reply and try `i` again. Now you have a {presentation:hn-comment}. The same distinction matters to `a`, which offers the object to [[agents-at-your-desk|Agent Desk]]. With an empty comment selection, press Left to choose the story instead.

To keep a reference without copying the discussion, start with the [[repl|Workbench REPL]] input empty. Middle-click a story or a reply. Check the numeric ID at the cursor. Splicing leaves the number in the input without evaluating it or fetching the item. Clear the field before taking another ID so the digits stay separate.

Wait for the comment counts, then press `c` to write a Markdown clipping to Notes. Zero loaded replies is a valid result. During a fetch or after an error you'll get **No clip**. The clipping can include up to five other comments from the first two levels. Clipping the same story again can replace the note, so keep annotations separately. That file can travel with a synced notebook. Removing the bookmark leaves the clipping in place. Treat any text you bring into [[llm-studio]] as material to review before sending.

## Under the hood

### Filter without fetching {#filter}

Open the Listener with {key:open-listener}. Paste this single line and click **Eval**. Which titles survive? The two bindings last only for the experiment.

```lisp
(let ((generix.hacker-news:*hn-mute-domains* '("quiet")) (generix.hacker-news:*hn-boost-predicates* (list (cons "LONG" (lambda (s) (> (generix.hacker-news:story-descendants s) 5)))))) (flet ((story (title n) (generix.hacker-news:make-hn-story :title title :domain title :descendants n))) (mapcar #'generix.hacker-news:story-title (generix.hacker-news:hn-apply-filters (list (story "first" 6) (story "quiet" 40) (story "last" 20)) :boosted-only-p t))))
```

Read the `=>` line for `("first" "last")`. Raise the threshold to 10 and only `"last"` remains. {sym:hn-apply-filters} drops muted stories before testing boosts. A mute pattern matches a substring of the domain or the full URL, ignoring case. Keep these predicates cheap. They run when the desktop rebuilds the list, and an error inside a predicate can look like a missed match.

### Is a byline a profile? {#profile}

A story already contains its author's name. To see what a profile adds, ask the local sample provider for one. This form constructs its own mock and sends no request.

```lisp
(generix.hacker-news:hn-fetch-user (make-instance 'generix.hacker-news:mock-hn-backend) "lisper")
```

Look for `lisper (14820 karma)`. The answer is a {presentation:hn-user}. Inspect it for the creation time and About text. If you were adding profiles to a story list, calling {sym:hn-fetch-user} for every visible byline could turn one page of stories into a page of extra requests. Fetch the selected profile once and check the author again before displaying a late reply.

### What does +3 count?

Suppose you selected a story at 12 comments. {sym:hn-mark-story-read} recorded 12 even if you read only the first reply. A fresh feed record with 15 descendants can now show +3. The calculation in {file:generix/apps/hacker-news/state.lisp} subtracts the previous count and clamps the result at zero. Deletions can mask additions. Selecting a saved snapshot with an older count can even move your baseline backwards.

## System design

### Two sources of order, two kinds of delay {#order}

Find the five fetch and search operations in {protocol:hn-backend-protocol}. Boosting and muting are absent. For the provider's part in the order, look at {sym:hn-fetch-feed} in {file:generix/apps/hacker-news/backends.lisp}. The normal **Best** path asks Algolia for stories above 150 points. Its fallback uses the Firebase best-stories list. **Top** uses a front-page tag or the Firebase top-stories list. Both normally request up to 30. A change in order after retry can start at the provider. To reproduce ranking complaints, record the source, received IDs and surviving IDs separately.

{sym:hn-fetch-comments} tries an Algolia tree and can fall back to individual Firebase items. The defaults cap the result at 120 comments and depth 8 with roots at zero. A fallback that can't get any usable replies because a request failed reports an error and leaves clipping blocked. A successful request can still produce an empty list, for instance when only deleted leaves remain. If one child arrives and another request fails, the first is usable. Check what you have before replacing an older clipping.

### Can two stories get mixed up? {#identity}

Imagine clicking story 5, then story 8, then story 5 again before the first request returns. Pick which replies belong on screen before reading the checks.

1. {sym:hn-app-select-story} clears the old discussion and its selected reply when you move. For each new request it advances a counter. Call the requests 1, 2 and 3. Clicking the same row while its request is pending shares that request. After a failure, clicking again starts a new one.
2. In {file:generix/apps/hacker-news/hacker-news.lisp}, `%hn-drain-inbox` checks both the request number and the story ID. Request 1 has the right story but the wrong number. Only 3 can install the discussion. A late failure for request 2 must also match the current kind of work and counter before it can replace the status. Feed and search share one counter. Comments have their own.
3. {sym:hn-app-clip-notes} checks that the discussion has arrived for this story. {sym:hn-format-story-markdown} checks the story ID on each reply and on the selection before generating text. Even a Lisp caller assembling its own list can get a mixed-up thread rejected.

The first check prevents a misleading screen. The last one protects a file that may survive the session. For the same question applied to streaming text, see [[llm-studio]].

## See also

[[nyxt]] · [[llm-studio]]
