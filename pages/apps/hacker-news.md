---
id: hacker-news
title: "Find one story worth revisiting"
label: "Folio networks"
precis: "Compare discussions, preview images, read personal timelines and save public replies."
type: task
reader: both
status: draft
part: apps
order: 60
covers:
  - file:generix/apps/smallweb/previews.lisp
  - file:generix/apps/smallweb/accounts.lisp
  - file:generix/apps/smallweb/feeds.lisp
  - file:generix/apps/smallweb/protocol.lisp
  - file:generix/apps/smallweb/transport.lisp
  - file:generix/lisp/ui-secret.lisp
  - file:generix/c/folio_tls.c
  - file:generix/tests/folio-reading.lisp
  - file:generix/tests/test-folio-transports.py
  - file:generix/apps/smallweb/gopher-art.lisp
  - file:generix/apps/smallweb/gopher-view.lisp
  - file:generix/apps/smallweb/pages.lisp
  - file:generix/apps/smallweb/library.lisp
  - file:generix/tests/folio-gopher-art.lisp
  - presentation:gopher-item
  - file:generix/apps/smallweb/hn/mastodon.lisp
  - file:generix/apps/smallweb/hn/timelines.lisp
  - file:generix/tests/folio-mastodon.lisp
  - presentation:mastodon-story
  - presentation:mastodon-comment
  - file:generix/apps/smallweb/hn/lemmy.lisp
  - file:generix/apps/smallweb/hn/communities.lisp
  - file:generix/tests/folio-lemmy.lisp
  - presentation:lemmy-story
  - presentation:lemmy-comment
  - file:generix/apps/smallweb/hn/lobsters.lisp
  - file:generix/apps/smallweb/hn/matches.lisp
  - file:generix/tests/folio-lobsters.lisp
  - presentation:lobster-story
  - presentation:lobster-comment
  - presentation:hn-user
  - sym:hn-fetch-user
  - protocol:hn-backend-protocol
  - app:folio
  - cmd:open-smallweb
  - cmd:open-hacker-news
  - sym:hn-fetch-feed
  - sym:hn-apply-filters
  - sym:hn-fetch-comments
  - presentation:hn-story
  - presentation:hn-comment
  - sym:hn-mark-story-read
  - file:generix/apps/smallweb/folio.lisp
  - file:generix/apps/smallweb/reader.lisp
  - file:generix/apps/smallweb/hn/reader.lisp
  - file:generix/apps/smallweb/hn/provider.lisp
  - file:generix/apps/smallweb/hn/store.lisp
  - file:generix/tests/test-folio-hn.lisp
  - file:generix/apps/smallweb/hn/widgets.lisp
  - file:generix/apps/smallweb/hn/backends.lisp
requires: []
verified: "2026-12-21 generix@ccbab4e"
---

# Find one story worth revisiting

Suppose you remember a discussion about a Lisp compiler. You want the original article, one good reply and a way to come back tomorrow. Each of those has a different address. The article belongs to its publisher, the reply to a Hacker News discussion and the bookmark to your local reader.

Run {cmd:open-smallweb} from {key:open-meta-run} to open {app:folio} without fetching a page. On a first visit, try a sample from Pine Ridge. The Sources pane also leads to the feed inbox, Gopher, Gemini and NomadNet. Click **Sources** to reveal it on a narrow screen.

## Narrow the list {#search}

1. Choose **Hacker News** or run {cmd:open-hacker-news}. Both use the same Folio window. Opening a public list while online contacts the provider. Browsing adds nothing to **Unread**. Refresh is manual.
2. Try **Top**, **New**, **Best**, **Ask**, **Show** or **Jobs**. Press `/`, enter `Lisp compiler` and press Return. The query goes to Algolia, so leave private names out. Choose another feed to leave search.
3. Toggle **Boosted** to see only local matches. Toggle it off to recover the other results. Use `j` and `k` to highlight a title. Watch the discussion stay put. Press Return or click the title to request its replies.
4. In **Discussion**, replies fill the reader pane. On a wide screen, use **List** and **Sources** to hide either pane. Replies rewrap as you hide or restore each pane. Use `z` to fold a branch, `Z` to fold or expand all, and `n` and `p` to jump between top-level replies. **Profile** fetches the selected commenter's details. **Submitter** looks up the author of the story. Press Escape to close the profile.
5. Press `h` for the list or `l` for the reader. On a narrow screen **Back** brings the list and its selection back into view. Press `r` to retry the focused pane after a failure.

**Story** uses the matching feed text when available, then falls back to the submission. A link to a publisher can arrive without article text. Try `f` for numbered links here. The same key in the list toggles **Boosted**. **Source** separates the HN discussion address from the article address. Lowercase `o` requests the article in the default browser and uppercase `O` requests the discussion. For the browser bridges, choose **Firefox / Nyxt / copy**. If neither bridge is connected, Folio tries the clipboard.

## Follow the same article on Lobsters {#matches}

1. Choose **Sources → Lobsters**. Try **Hottest**, **Newest** or **Active**. Press `/`, type `lisp` and press Return to read that tag. **Next** and **Prev** keep the tag. If the service asks you to slow down, wait before retrying with `r`.
2. Open a submission. Its tags appear above the title. Fold one branch with `z`. The **Feed**, **HN**, **Lobsters**, **Lemmy** and **Mastodon** buttons appear when Folio has seen the same article in more than one place. Each discussion button shows the reply count. If several submissions on one network match, choose one from the list.
3. Choose **Feed** for the entry from your library. Reading a discussion leaves that entry's unread flag alone. Opening **Feed** marks it read. The **Story** tab also lets you read the matching text while keeping the submission selected.
4. Choose **HN**, then **Lobsters**. Each discussion remembers its selection, folds and scroll position. The first time you open a discussion, Folio requests replies only from the network you chose.
5. To check a surprising match, choose **Source** and compare the two addresses. **Separate this submission** removes it from the group. Return to the same submission and choose **Source → Restore article matches** to undo that choice.

Matching happens in this window using public article links from lists you have browsed and entries in your local library. A matching title alone means nothing. Different paths, query order or fragments keep articles apart. Folio never asks another network to search for a match.

## Keep one Lemmy community in your inbox {#lemmy}

1. Choose **Sources → Lemmy**. Enter a browsing server such as `lemmy.world`. Folio supports public Lemmy 0.19 servers with API v3. If you see a version or access warning, choose another public server.
2. Enter `technology` beside **!** and press **Go**. For a community hosted elsewhere, enter its full name, such as `!technology@lemmy.world`. Your browsing server must know that community. It supplies the posts and replies.
3. Try **Local** for communities hosted on the browsing server, then **All** for the wider public list it knows. Choose **Hot**, **New**, **Active** or **Top day** and try **Next**. Keys `1`, `2` and `3` switch between **Community**, **Local** and **All**.
4. Return to **Community** and choose **Add to Inbox**. Open **Unread**. Only posts from communities you explicitly include join your feed entries. Loading another page or refreshing the community list with `r` updates this local copy. Folio never follows a community on your behalf.
5. Open a post. **Discussion** names the community and the server supplying the replies. Compare the two addresses in **Source**. The local number belongs to the browsing server. **Open original discussion** uses the address supplied by the original publisher.
6. In **Lemmy → Communities**, choose **Open copy** to read offline or **Remove** to stop including a community. Removing it leaves **Saved** and **Replies** intact. Use `4` or `5` to find them.

A post or community marked NSFW stays hidden until you choose **Show content**. Folio excludes these posts from matching and the local inbox. The inbox keeps up to 100 posts per community and server in `lemmy-inbox.json`. Saved items and read flags live separately in `lemmy.json`. Lemmy clips go to `Clippings/Lemmy/`.

## Read a Mastodon account without signing in {#mastodon}

1. In **Sources → Mastodon**, enter `mastodon.social` in **Server**. Enter `@mastodon` in **@ / #** and choose **Go**. Try a remote address such as `@user@server` or a hashtag such as `#opensource`. Your browsing server has to know the account.
2. **Local** shows public posts from this server. **Federated** includes other servers it knows about. Some servers require login for these timelines. Try a public account, a tag or another server if you see that message. Use `1`, `2`, `3` and `4` for **Local**, **Federated**, **Account** and **Tag**.
3. Open a post. On a boost, look for the original author below the name of the person who shared it. **Browse account** opens that author's posts. **Earlier posts** shows the available parent chain. The replies may have gaps because the server only knows part of a conversation.
4. Choose **Show content** to reveal a warning or select a reply and choose **Show reply**. Returning with **Back** closes the warning again. Clips keep the warning in place of the text. **Media** and **Reply media** show descriptions. Opening an attachment in your browser contacts its host.
5. From **Account**, choose **Add to Inbox**. Only the public posts by that account join your local inbox. Boosts, sensitive posts and display-only responses stay out. Loading another account page or pressing `r` updates your copy. This public copy requires no login, follow or automatic polling.
6. Open **Inbox list** to review or remove a copy offline. Removing it leaves **Saved** (`5`) and **Replies** (`6`) intact.

Folio keeps up to 100 posts per account and browsing server in `mastodon-inbox.json`. It stores saved posts, saved replies and read flags in `mastodon.json`. Find clips in `Clippings/Mastodon/`.

## Preview an image or link {#previews}

1. Open **Samples** and choose **A packet from Pine Ridge**. Find **Previews** at the bottom. Choose **Ask first**. The picture folds away. Choose **Show image details** to see it again.
2. Compare **Text only**, which keeps links and image descriptions, with **Inline**, which shows local pictures and summaries supplied by a public feed or server. Try the change offline.
3. On a public post or a feed entry, try **Preview link** or **Load image**. Check the address and choose **Load once** or **Cancel**. Loading contacts that host and reveals your network address. A thumbnail needs its own approval. Opening a warning with **Show content** sends no image request. Use **Hide content** in Discussion to close it again.
4. Use **Clear downloaded previews** to drop the pictures and summaries you fetched. Folio keeps up to six in this window. The links survive a failed request or a trip offline.

Folio can read PNG images. JPEG, WebP and GIF previews also need `ffmpeg`. Only the first frame is shown. An image over 4 MiB or 4,194,304 pixels exceeds the preview limit. A link may have no summary, or its page may redirect to a different site. You can still open the original.

## Open a personal list {#accounts}

Choose **Accounts** in the footer. Your public document stays open underneath. Pick the service you want to read.

- **Mastodon**. Check the server name and choose **Continue**. Approve read access in your browser, then paste the code within ten minutes. Look for your account and server above **Home** posts.
- **Lemmy**. Check that this is your own v3 server. Enter your username or email, password and one-time code if required. Lemmy can issue a session with write access. Folio uses it only to read **Subscribed**.
- **Lobsters**. Sign in on the web and copy your personal RSS address with its tag filters. Choose **Connect** and paste it into the masked field. Confirm the server to open **Filtered**.
- **RSS / Atom**. Paste a private HTTPS feed address here to read **Members**. Keep the address out of the public subscription box. The **Paste** button leaves the system clipboard unchanged.
- **Hacker News**. Sign in on the website. **Reply in browser** opens a discussion there for voting and replying. Your browser keeps its cookies. Lobsters discussions have the same shortcut.

Use **Refresh** for new items. **Public** returns to your article. Choose **Accounts** again to reopen the list or **Switch** to change accounts. **Disconnect** clears this connection locally. To revoke access on the server, use its website. Private lists show text and descriptions without loading external images. They stay out of the Inbox, history, saved articles, Notes, Inspector and Agent Desk.

Connections end when you close this window or after eight hours, whichever comes first. If access expires earlier, reconnect. If the server refuses authorization, check the server address, credentials and supported login method. You can continue browsing publicly.

**Gemini** asks for an identity on the capsule page. Verify the server key first. If a certificate is requested, check the full address. Enter the absolute path of a private PEM file containing the certificate followed by the matching unencrypted key. Use an ordinary file you own with mode `0600`. Choose **Use once**. The response stays private. Future requests start as a guest. Gopher and NomadNet also use guest access.

## Read a Gopher ring in color {#gopher-art}

1. In **Inbox**, choose **All**. If your own library is open, click **Samples** at the bottom of the list. Open **chate.io** under **Bookmarks**. This radio sunset and its two links work offline. To visit the live site separately, enter `gopher://chate.io/1` in the address bar and choose **Open**.
2. Look at the tower in **ANSI**, then switch to **Plain**. The colors disappear and the tower stays in place. **Escapes** shows the instructions behind the picture. Changing views uses the same local copy.
3. On a narrow screen, choose **Fit** to see the whole picture. Choose **80 cols** for larger letters and use the horizontal scrollbar to see the other side. Press `f` to number the links. Follow **Network map.txt** and use **Back** to return.

The controls appear on pages with artwork or formatting. **Save** keeps the artwork for offline reading. **Clip** keeps the text you see, without the terminal commands.

## Decide what to keep {#save}

Press `b` to save a submission. Choose **Save reply** on one comment, then click **Online** to work offline. Open **Saved** in the library and compare **Stories** and **Replies**. The first keeps the submission at the time of saving. The second opens the selected comment with its ancestors. Neither archives the publisher's page or every reply. The browser actions are blocked offline.

Choose **Unsave reply** to remove that reply. Pressing `b` again on the saved story removes its snapshot and leaves your reading history intact. Click **Offline** to go online again.

Try `i` in the list to inspect a {presentation:hn-story}. In the discussion, select a reply and try `i` again for a {presentation:hn-comment}. Pressing `a` offers the selected object to [[agents-at-your-desk|Agent Desk]]. Use `c` to preview a Markdown clipping. Check the author, story and reply permalink. Escape cancels. **Write to Notes** creates a new file in `Clippings/HN/`. Notes can sync to another machine. Unsaving in Folio leaves the clipping intact.

In **Saved**, each network has its own **Stories** and **Replies**. Lobsters keeps its snapshots and read flags in `generix/smallweb/lobsters.json` under your data directory. Your choices about separating submissions live in `separate.json` alongside it. A saved reply can include a placeholder for a missing parent.

### Recover older saves {#migration}

On first use, Folio reads the standalone reader's `~/.local/share/generix/hn-state.sexp`. It writes its own versioned `generix/smallweb/hacker-news.json` under the data directory, normally `~/.local/share/`. The feed library is separate. If import fails, preserve the files, restore a valid legacy copy from backup and retry. Once the new file exists it takes precedence. Restore that file from backup if it becomes unreadable.

Folio is now the only Hacker News reader. The old file stays intact, so opening the source cannot overwrite the original saves. Only Folio’s JSON file includes replies you saved after moving. Back up that file before attempting recovery.

Existing Listener forms such as `(generix.hacker-news:open-hacker-news :feed :best)` still open Folio. The old package name is an alias for `generix.folio-hn`. There is no separate window or mode switch.

## Under the hood

### Filter without fetching {#filter}

Open the Listener with {key:open-listener}. Paste this single line and click **Eval**. Which titles survive? The two bindings last only for the experiment.

```lisp
(let ((generix.folio-hn:*hn-mute-domains* '("quiet")) (generix.folio-hn:*hn-boost-predicates* (list (cons "LONG" (lambda (s) (> (generix.folio-hn:story-descendants s) 5)))))) (flet ((story (title n) (generix.folio-hn:make-hn-story :title title :domain title :descendants n))) (mapcar #'generix.folio-hn:story-title (generix.folio-hn:hn-apply-filters (list (story "first" 6) (story "quiet" 40) (story "last" 20)) :boosted-only-p t))))
```

Read the `=>` line for `("first" "last")`. Raise the threshold to 10 and only `"last"` remains. {sym:hn-apply-filters} drops muted stories before testing boosts. A mute pattern matches a substring of the domain or the full URL, ignoring case. Keep these predicates cheap. They run when the desktop rebuilds the list, and an error inside a predicate can look like a missed match.

### Is a byline a profile? {#profile}

A story already contains its author's name. To see what a profile adds, ask the local sample provider for one. This form constructs its own mock and sends no request.

```lisp
(generix.folio-hn:hn-fetch-user (make-instance 'generix.folio-hn:mock-hn-backend) "lisper")
```

Look for `lisper (14820 karma)`. The answer is a {presentation:hn-user}. Inspect it for the creation time and About text. If you were adding profiles to a story list, calling {sym:hn-fetch-user} for every visible byline could turn one page of stories into a page of extra requests. Fetch the selected profile once and check the author again before displaying a late reply.

### What does +3 count?

Suppose you loaded a discussion at 12 comments. {sym:hn-mark-story-read} recorded 12 even if you read only the first reply. A fresh feed record with 15 descendants can now show +3. The calculation in {file:generix/apps/smallweb/hn/store.lisp} subtracts the previous count and clamps the result at zero. Deletions can mask additions. Highlighting another row leaves the count alone.

## System design

### Two sources of order, two kinds of delay {#order}

Find the five fetch and search operations in {protocol:hn-backend-protocol}. Boosting and muting are absent. For the provider's part in the order, look at {sym:hn-fetch-feed} in {file:generix/apps/smallweb/hn/backends.lisp}. The normal **Best** path asks Algolia for stories above 150 points. Its fallback uses the Firebase best-stories list. **Top** uses a front-page tag or the Firebase top-stories list. Both normally request up to 30. A change in order after retry can start at the provider. To reproduce ranking complaints, record the source, received IDs and surviving IDs separately.

{sym:hn-fetch-comments} tries an Algolia tree and can fall back to individual Firebase items. The defaults cap the result at 120 comments and depth 8 with roots at zero. A fallback that can't get any usable replies because a request failed reports an error. A successful request can still produce an empty list, for instance when only deleted leaves remain. If one child arrives and another request fails, the first is usable. Check what you have before clipping a reply.

### Can two stories get mixed up? {#identity}

Imagine clicking story 5, then story 8, then story 5 again before the first request returns. Pick which replies belong on screen before reading the checks.

1. The reader in {file:generix/apps/smallweb/hn/reader.lisp} keeps a highlighted row separate from the open discussion. Pressing Return starts a new request when you change stories. Selecting the same story again while its discussion is loading shares the pending request.
2. Folio keeps a separate identity for list and detail requests in {file:generix/apps/smallweb/hn/provider.lisp}. Only the third operation matches the current detail, even though the first has the same story ID. The same check applies to failures. The queue in {file:generix/apps/smallweb/folio.lisp} keeps one pending request per kind, with the visible detail first.
3. A saved reply starts at the selection. The store walks the parent IDs to the root and validates the chain before publishing the new file. In {file:generix/apps/smallweb/hn/store.lisp}, each stored ID carries its provider and instance. Folio's clip preview checks the selection against the submission and includes only the selected reply.

Try the local fixture in {file:generix/tests/test-folio-hn.lisp}. Predict which comments survive if you save a nested reply and reopen it offline. The check compares both IDs and the number of provider calls.

### Why a reply can have a missing parent

The list in {file:generix/apps/smallweb/hn/lobsters.lisp} supplies a {presentation:lobster-story}. A discussion returns a flat array of replies. Folio follows parent IDs to place each {presentation:lobster-comment} under its parent. An unavailable parent gets a placeholder. A cycle fails the request. Folio displays up to 120 rows, with top-level replies at depth zero and the last visible level at eight.

Try the fixture in {file:generix/tests/folio-lobsters.lisp}. Two submissions share a title, but only one has the feed entry's link. In {file:generix/apps/smallweb/hn/matches.lisp}, the match ignores scheme and hostname case and removes the default port. The network and native ID still identify each submission. Saving a reply on one network leaves the other untouched.

### Whose post 42 is this?

Try the two servers in {file:generix/tests/folio-lemmy.lisp}. Each has a post 42 and a reply 11. The provider in {file:generix/apps/smallweb/hn/lemmy.lisp} keeps the server name with each local ID. A {presentation:lemmy-story} and its {presentation:lemmy-comment} also carry their original federated addresses. Folio checks those addresses when loading a thread. A second server can rank and number the same article differently. The local list in {file:generix/apps/smallweb/hn/communities.lisp} preserves the server you chose.

### Who shared the post?

In {file:generix/tests/folio-mastodon.lisp}, two people share the same post. The reader in {file:generix/apps/smallweb/hn/mastodon.lisp} uses the outer boost number to find the next page. The original post number and browsing server identify the {presentation:mastodon-story}. Each {presentation:mastodon-comment} keeps its own warning. The controls in {file:generix/apps/smallweb/hn/timelines.lisp} reset reveals when restoring a view.

### Can a picture change a link?

For a {presentation:gopher-item}, {file:generix/apps/smallweb/pages.lisp} separates the address fields first. Drawing a label over an earlier word cannot change the link. The display text uses UTF-8 with a CP437 fallback for older bulletin board art.

The parser in {file:generix/apps/smallweb/gopher-art.lisp} can move a cursor, set colors and erase cells within an 80-column grid. It ignores clipboard requests, terminal queries and link commands. The widget in {file:generix/apps/smallweb/gopher-view.lisp} draws that grid. The **Escapes** view shows up to 8,192 characters per block. The shelf in {file:generix/apps/smallweb/library.lisp} keeps the original display text alongside the rendered words. The offline checks in {file:generix/tests/folio-gopher-art.lisp} reload a saved menu and verify both the colors and the destination.

### Where do the credentials go?

The feed parser in {file:generix/apps/smallweb/feeds.lisp} records an image address and description. The reader in {file:generix/apps/smallweb/previews.lisp} makes each approved request through the public transport. Every redirect must remain on the same origin. The preview sends no cookies, account credentials or referring page.

The masked input in {file:generix/lisp/ui-secret.lisp} accepts a per-field capacity of up to 4,096 characters. {file:generix/apps/smallweb/accounts.lisp} passes credentials through standard input to a separate HTTPS request with redirects disabled. {file:generix/apps/smallweb/protocol.lisp} keeps request details out of printed representations. The checks in {file:generix/tests/folio-reading.lisp} cover switching users on one server and disconnecting before a reply arrives.

For Gemini, {file:generix/apps/smallweb/transport.lisp} passes the chosen file path to {file:generix/c/folio_tls.c} for one connection. The helper checks the server key during the handshake before it sends the client certificate. The local server in {file:generix/tests/test-folio-transports.py} changes keys to check this behavior.

## See also

[[nyxt]] · [[llm-studio]]
