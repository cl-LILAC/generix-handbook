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
  - protocol:hn-backend-protocol
  - app:hacker-news
  - cmd:open-hacker-news
  - sym:hn-fetch-feed
  - sym:hn-apply-filters
  - sym:hn-fetch-comments
  - sym:hn-app-select-story
  - sym:hn-mark-story-read
  - sym:hn-app-open-article
  - file:generix/apps/hacker-news/backends.lisp
  - file:generix/apps/hacker-news/state.lisp
  - file:generix/apps/hacker-news/hacker-news.lisp
requires: []
verified: "2026-12-18 generix@bb92f7f"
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

**Refresh** repeats the current search or feed request. It can also leave the same selected story's loaded discussion in place. For a fresh comparison, select a different story, wait for it to load, then return. The reader limits the discussion it displays. A count of 300 on a story doesn't mean you can reach all 300 replies by unfolding branches.

## Decide what to keep {#save}

Choose a story you haven't saved. With focus outside the search field, press `b`. Look for the star. Switch to **Saved** and find the title again. To undo, select this same story and press `b` once more. This removes its bookmark. Read history remains.

**Saved** starts from local story snapshots. The saved title, score, text and comment count can age. Selecting an entry can still fetch its comments over the network. Even the automatic selection when the list appears can do this. The local file normally lives at `~/.local/share/generix/hn-state.sexp`. It also keeps read IDs and last-seen comment counts.

For a link, lowercase `o` requests the article and uppercase `O` requests the discussion. Check [[nyxt]] first. If the browser bridge is offline, the standard fallback tries to replace the clipboard with the URL and can also ask the desktop to open it via `xdg-open`. The article action marks the story read before attempting the handoff. A status message about opening is only evidence of the request.

For a durable excerpt, `c` writes a Markdown clipping to Notes using the selected story and thread context. Check that the comments belong to the right story first. The clipping can include up to five other comments from the first two levels. Clipping the same story again can replace the note, so keep annotations separately. That file can travel with a synced notebook. Removing the bookmark leaves the clipping in place. Treat any text you bring into [[llm-studio]] as material to review before sending.

## Under the hood

### Filter without fetching {#filter}

Open the Listener with {key:open-listener}. Paste this single line and click **Eval**. Which titles survive? The two bindings last only for the experiment.

```lisp
(let ((generix.hacker-news:*hn-mute-domains* '("quiet")) (generix.hacker-news:*hn-boost-predicates* (list (cons "LONG" (lambda (s) (> (generix.hacker-news:story-descendants s) 5)))))) (flet ((story (title n) (generix.hacker-news:make-hn-story :title title :domain title :descendants n))) (mapcar #'generix.hacker-news:story-title (generix.hacker-news:hn-apply-filters (list (story "first" 6) (story "quiet" 40) (story "last" 20)) :boosted-only-p t))))
```

Read the `=>` line for `("first" "last")`. Raise the threshold to 10 and only `"last"` remains. {sym:hn-apply-filters} drops muted stories before testing boosts. A mute pattern matches a substring of the domain or the full URL, ignoring case. Keep these predicates cheap. They run when the desktop rebuilds the list, and an error inside a predicate can look like a missed match.

### What does +3 count?

Suppose you selected a story at 12 comments. {sym:hn-mark-story-read} recorded 12 even if you read only the first reply. A fresh feed record with 15 descendants can now show +3. The calculation in {file:generix/apps/hacker-news/state.lisp} subtracts the previous count and clamps the result at zero. Deletions can mask additions. Selecting a saved snapshot with an older count can even move your baseline backwards.

## System design

### Two sources of order, two kinds of delay {#order}

Find the five fetch and search operations in {protocol:hn-backend-protocol}. Boosting and muting are absent. For the provider's part in the order, look at {sym:hn-fetch-feed} in {file:generix/apps/hacker-news/backends.lisp}. The normal **Best** path asks Algolia for stories above 150 points. Its fallback uses the Firebase best-stories list. **Top** uses a front-page tag or the Firebase top-stories list. Both normally request up to 30. A change in order after retry can start at the provider. To reproduce ranking complaints, record the source, received IDs and surviving IDs separately.

{sym:hn-fetch-comments} tries an Algolia tree and can fall back to individual Firebase items. The defaults cap the result at 120 comments and depth 8 with roots at zero. A later failure can also arrive after you've moved on. In {file:generix/apps/hacker-news/hacker-news.lisp}, `%hn-drain-inbox` checks sequence numbers for successful results, but its error branch ignores the number. An old failure can replace a newer status.

A better boundary for clipping would pair each displayed thread with its story ID, disable clipping during a mismatch and check the ID again before writing. Likewise, tag each failure with the request kind and check its sequence before updating status. Neither safeguard requires changing how stories rank.

## See also

[[nyxt]] · [[llm-studio]]
