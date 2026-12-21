---
id: hacker-news
title: "Find one story worth revisiting"
label: "Hacker News in Folio"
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
  - app:folio
  - cmd:open-smallweb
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
  - file:generix/apps/smallweb/folio.lisp
  - file:generix/apps/smallweb/reader.lisp
  - file:generix/apps/folio-hn/reader.lisp
  - file:generix/apps/folio-hn/provider.lisp
  - file:generix/apps/folio-hn/store.lisp
  - file:generix/tests/test-folio-hn.lisp
  - file:generix/apps/hacker-news/widgets.lisp
  - file:generix/apps/hacker-news/backends.lisp
  - file:generix/apps/hacker-news/state.lisp
  - file:generix/apps/hacker-news/hacker-news.lisp
requires: []
verified: "2026-12-20 generix@25a0f1e"
---

# Find one story worth revisiting

Suppose you remember a discussion about a Lisp compiler. You want the original article, one good reply and a way to come back tomorrow. Each of those has a different address. The article belongs to its publisher, the reply to a Hacker News discussion and the bookmark to your local reader.

Run {cmd:open-smallweb} from {key:open-meta-run} to open {app:folio} without fetching a page. On a first visit, try a sample from Pine Ridge. The Sources pane also leads to the feed inbox, Gopher, Gemini and NomadNet. Click **Sources** to reveal it on a narrow screen.

## Narrow the list {#search}

1. Choose **Hacker News** or run {cmd:open-hacker-news}. Both use the same Folio window. Opening a public list while online contacts the provider. Browsing adds nothing to **Unread**. Refresh is manual.
2. Try **Top**, **New**, **Best**, **Ask**, **Show** or **Jobs**. Press `/`, enter `Lisp compiler` and press Return. The query goes to Algolia, so leave private names out. Choose another feed to leave search.
3. Toggle **Boosted** to see only local matches. Toggle it off to recover the other results. Use `j` and `k` to highlight a title. Watch the discussion stay put. Press Return or click the title to request its replies.
4. In **Discussion**, use `z` to fold a branch, `Z` to fold or expand all, and `n` and `p` to jump between top-level replies. **Profile** fetches the selected commenter's details. **Submitter** looks up the author of the story. Press Escape to close the profile.
5. Press `h` for the list or `l` for the reader. On a narrow screen **Back** brings the list and its selection back into view. Press `r` to retry the focused pane after a failure.

**Story** shows the submitted text when available. A link to a publisher can arrive without article text. Try `f` for numbered links here. The same key in the list toggles **Boosted**. **Source** separates the HN discussion address from the article address. Lowercase `o` requests the article in the default browser and uppercase `O` requests the discussion. For the browser bridges, choose **Firefox / Nyxt / copy**. If neither bridge is connected, Folio tries the clipboard.

## Decide what to keep {#save}

Press `b` to save a submission. Choose **Save reply** on one comment, then click **Online** to work offline. Open **Saved** in the library and compare **Stories** and **Replies**. The first keeps the submission at the time of saving. The second opens the selected comment with its ancestors. Neither archives the publisher's page or every reply. The browser actions are blocked offline.

Choose **Unsave reply** to remove that reply. Pressing `b` again on the saved story removes its snapshot and leaves your reading history intact. Click **Offline** to go online again.

Try `i` in the list to inspect a {presentation:hn-story}. In the discussion, select a reply and try `i` again for a {presentation:hn-comment}. Pressing `a` offers the selected object to [[agents-at-your-desk|Agent Desk]]. Use `c` to preview a Markdown clipping. Check the author, story and reply permalink. Escape cancels. **Write to Notes** creates a new file in `Clippings/HN/`. Notes can sync to another machine. Unsaving in Folio leaves the clipping intact.

### Recover older saves {#migration}

On first use, Folio reads the standalone reader's `~/.local/share/generix/hn-state.sexp`. It writes its own versioned `generix/smallweb/hacker-news.json` under the data directory, normally `~/.local/share/`. The feed library is separate. If import fails, preserve the files, restore a valid legacy copy from backup and retry. Once the new file exists it takes precedence. Restore that file from backup if it becomes unreadable.

For temporary access to the original {app:hacker-news} reader, evaluate this form in the Listener. Its changes stay in the old store. Run the normal command again to return to Folio. Later edits in the standalone window do not sync back.

```lisp
(let ((generix.hacker-news:*standalone-hacker-news-p* t)) (generix.hacker-news:open-hacker-news))
```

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

Suppose you loaded a discussion at 12 comments. {sym:hn-mark-story-read} recorded 12 even if you read only the first reply. A fresh feed record with 15 descendants can now show +3. The calculation in {file:generix/apps/hacker-news/state.lisp} subtracts the previous count and clamps the result at zero. Deletions can mask additions. Highlighting another row leaves the count alone.

## System design

### Two sources of order, two kinds of delay {#order}

Find the five fetch and search operations in {protocol:hn-backend-protocol}. Boosting and muting are absent. For the provider's part in the order, look at {sym:hn-fetch-feed} in {file:generix/apps/hacker-news/backends.lisp}. The normal **Best** path asks Algolia for stories above 150 points. Its fallback uses the Firebase best-stories list. **Top** uses a front-page tag or the Firebase top-stories list. Both normally request up to 30. A change in order after retry can start at the provider. To reproduce ranking complaints, record the source, received IDs and surviving IDs separately.

{sym:hn-fetch-comments} tries an Algolia tree and can fall back to individual Firebase items. The defaults cap the result at 120 comments and depth 8 with roots at zero. A fallback that can't get any usable replies because a request failed reports an error. A successful request can still produce an empty list, for instance when only deleted leaves remain. If one child arrives and another request fails, the first is usable. Check what you have before clipping a reply.

### Can two stories get mixed up? {#identity}

Imagine clicking story 5, then story 8, then story 5 again before the first request returns. Pick which replies belong on screen before reading the checks.

1. The original reader uses {sym:hn-app-select-story} and request counters in {file:generix/apps/hacker-news/hacker-news.lisp}. Its {sym:hn-app-open-article} and {sym:hn-app-clip-notes} actions belong to that reader. Its {sym:hn-format-story-markdown} can include several replies.
2. Folio keeps a separate identity for list and detail requests in {file:generix/apps/folio-hn/provider.lisp}. Only the third operation matches the current detail, even though the first has the same story ID. The same check applies to failures. The queue in {file:generix/apps/smallweb/folio.lisp} keeps one pending request per kind, with the visible detail first.
3. In {file:generix/apps/folio-hn/reader.lisp}, a saved reply starts at the selection. The store walks the parent IDs to the root and validates the chain before publishing the new file. In {file:generix/apps/folio-hn/store.lisp}, each stored ID carries its provider and instance. Folio's clip preview checks the selection against the submission and includes only the selected reply.

Try the local fixture in {file:generix/tests/test-folio-hn.lisp}. Predict which comments survive if you save a nested reply and reopen it offline. The check compares both IDs and the number of provider calls.

## See also

[[nyxt]] · [[llm-studio]]
