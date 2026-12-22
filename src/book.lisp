(in-package #:generix-handbook)

;; Volumes share one address space for page ids and search. Each one also
;; builds on its own, so a change in Studio needn't block a desktop preview.
(defparameter *volumes*
  '((:id "desktop" :label "Desktop" :title "The Generix desktop"
     :files "pages/desktop/*.md" :output "DESKTOP.md"
     :tests (desk-settings desk-config desk-windows dividing window-policy desk-panel desk-objects desk-calendar desk-lisp desk-world epoch
             escape names input themes)
     :intro "Start at the clock. Open a window, change how the keyboard works and follow your edit through the running Lisp image and back to disk."
     :groups (("inside-generix" . "Get oriented") ("bindings" . "Everyday mechanics")
              ("settings" . "Change the system") ("calendar" . "Applications")
              ("ownership" . "System investigation")))
    (:id "workbench" :label "Workbench" :title "Working in the live desktop"
     :files "pages/workbench/*.md" :output "WORKBENCH.md"
     :intro "Look up a command, open its definition and follow the next keystroke to the right pane. Before saving anything, find out which copy you have."
     :tests (bench-book bench-routes workbench-languages tour notes-mcp)
     :groups (("workbench" . "Follow the focus") ("notes" . "Keep your place")
              ("glish" . "Other languages")))
    (:id "apps" :label "Applications" :title "Everyday applications"
     :files "pages/apps/*.md" :output "APPS.md"
     :intro "Follow a playing song to the right speakers. Measure a window, a process and a frame. Then see what an application can tell you about a service it depends on."
     :tests (desk-apps pixels network-apps quota)
     :groups (("hardware-rack" . "Devices and signals") ("lispcalc" . "Measurements")
              ("hacker-news" . "Connected apps")))
    (:id "sessions" :label "Sessions" :title "Sessions, agents and terminals"
     :files "pages/agents/*.md" :output "SESSIONS.md"
     :intro "Leave a mark in a shell and find it from another client. Then trace who owns the process, who can type, and where an approval goes."
     :tests (agents-book agent-desk switchyard session-focus attention)
     :groups (("side2" . "Keep a session") ("cl-side2" . "Follow the connection")
              ("agents-at-your-desk" . "Work with agents")))
    (:id "system" :label "LILAC OS" :title "Running LILAC OS"
     :files "pages/system/*.md" :output "SYSTEM.md"
     :intro "Find the running generation. Follow an unhealthy service to its supervisor, look for evidence in the log, and learn which decisions survive a reboot."
     :tests (system-book transfer)
     :groups (("generations" . "Read the running machine") ("lilac-ctl" . "Control and recovery")
              ("herbarium" . "Decide what to install")))
    (:id "build" :label "Building Generix" :title "Building Generix"
     :files "pages/build/*.md" :output "BUILD.md"
     :intro "Make a window that measures its own work. Use it to see what happens between a button press and the moment a new picture reaches the display."
     :tests (lisp-machine contracts compositor typography)
     :groups (("architecture" . "A working instrument") ("compositor" . "Type and pixels")))
    (:id "chroma" :label "CHROMA Studio" :title "Inside CHROMA Studio"
     :files "pages/*.md" :output "CHROMA.md"
     :intro "Start with a slime, build a cartridge, then find out what happens when two windows edit different games."
     :groups (("chroma" . "Getting oriented") ("chroma-cartridge" . "The cartridge")
              ("studio-palette" . "Editing & debugging") ("studio-automation" . "Tools & design")))))

(defun volume-by-id (id)
  (find id *volumes* :key (lambda (v) (getf v :id)) :test #'equal))

(defparameter *reading-routes*
  '(("How do I put a shortcut back?" "first-steps" "bindings" "settings")
    ("Can I change this without restarting?" "live-lisp" "workbench" "repl" "lifetimes")
    ("Which copy did I change?" "files" "editor" "notes" "notes-mcp" "builder")
    ("Which decisions belong to the server?" "side2" "cl-side2" "two-writers" "terminals" "terminal-read" "attention")
    ("Where did this command run?" "glish" "shell-state" "jobs" "command-lines" "rescue" "lilac-ctl" "generations")
    ("Which program handles this request?" "manual-search" "host-tools" "boot-helpers" "login-helpers" "install-hooks" "packages")
    ("Who started this desktop?" "pid1" "login" "generations" "world" "next-login")
    ("Which changes survive a reboot?" "epoch" "generations" "services" "recovery")
    ("How did that window get drawn?" "architecture" "ui-toolkit" "compositor" "colophon")
    ("What changed on the cartridge?" "chroma" "studio-frame" "chroma-cartridge" "studio-live")))

(defun reading-routes (pages)
  (coerce
   (loop for (question . chapters) in *reading-routes*
         for complete = (every (lambda (id) (find id pages :key #'page-id :test #'equal)) chapters)
         when complete collect (list :question question :chapters (coerce chapters 'vector))
         when (and (full-edition-p pages) (not complete))
           do (error "Incomplete reading route for ~A" question))
   'vector))

(defun volume-pages (volume pages)
  (remove-if-not (lambda (p) (equal (getf volume :id) (getf p :volume))) pages))

(defun volume-group (page)
  (cdr (assoc (page-id page) (getf (volume-by-id (getf page :volume)) :groups)
              :test #'equal)))

;; Recorded rows at eight pixels with a primary font containing only M.
;; tests/typography.lisp checks every bit against the running C renderer.
(defparameter *fallback-strikes*
  #((:name "Checked" :char "☑" :rows #(#xff #x81 #x83 #x85 #xc9 #xb1 #x81 #xff))
    (:name "Empty" :char "☐" :rows #(#xff #x81 #x81 #x81 #x81 #x81 #x81 #xff))
    (:name "Arrow" :char "↗" :rows #(#x00 #x3e #x06 #x0a #x12 #x22 #x40 #x00))
    (:name "Lambda" :char "λ" :rows #(#x60 #x10 #x10 #x18 #x28 #x24 #x44 #x42))
    (:name "Half" :char "½" :rows #(#x41 #xc2 #x44 #xe8 #x16 #x21 #x42 #x87))))

;; Only these local files may be embedded. An author cannot use Markdown to
;; read arbitrary paths from the build machine. No generated art or mock UI.
(defparameter *figures*
  '(("inside-generix" "clock"
     ("clock" "Workspace" "The Listener at left counts two windows in DEV. Calendar at right has tomorrow selected. The clock at the bottom opened it."))
    ("first-steps" "commands"
     ("launcher" "Meta-Run" "The > prefix selected Cmds. Return will run open-calendar. The Listener underneath lists the floating dialog as a third window."))
    ("first-steps" "handbook"
     ("questions" "Read by question" "Follow Which copy did I change? from File Browser to Notes. Back returns to the question, even after crossing a volume boundary.")
     ("native" "Handbook and Settings" "Handbook lists three keys for the plain command. Settings includes a fourth row, Super+r. Its extra argument selects the Apps tab."))
    ("inside-generix" "neighbors"
     ("nested" "Two sessions" "Read the two Listener lists. One counts two windows. The other counts one. Both are right."))
    ("front-panel" "customize"
     ("panel" "Bar Customizer" "Find Apps Drawer between Workbench and Activities. Compare those rows with the buttons at bottom left."))
    ("bindings" "find"
     ("shortcuts" "Keybindings" "Four rows for open-meta-run. Only the bottom one passes a prefix."))
    ("presentations" "command"
     ("object" "Object Inspector" "The Listener at left holds a command object. The Inspector at right shows its argument type and documentation."))
    ("windows" "split"
     ("object" "Side by side" "The two windows are each 702 pixels wide and 776 high.")
     ("stacked" "Stacked" "The same two windows now measure 1416 by 382. The selected command survived the change."))
    ("world" "review"
     ("review" "World" "A disposable desktop offers one REPL definition for review. The running generation is gen-001. Record would write the form to the fork."))
    ("calendar" "agenda"
     ("agenda" "Calendar" "Leap day with one appointment. The new daily note indicator means the note has yet to be created."))
    ("workbench" "examiner"
     ("examiner" "Examiner" "The filter leaves one command. Its documentation and the Open Source button come from the running Workbench.")
     ("declaration" "Handbook" "The reference identifies the package and the accepted argument. Read in context takes you to a chapter that uses this command."))
    ("workbench" "split"
     ("workbench-split" "Find the call" "Read down from the highlighted definition at left to (display-docs app (docs-section app)). The right pane still has the same filter."))
    ("epoch" "map"
     ("epoch-map" "A sample inventory" "The selected desktop is local-008. The two desktop headings still read gen-007. Which change is actually scheduled?"))
    ("next-login" "button"
     ("other-fork" "The other login" "In this sample inventory, the host found gen-010. Its working copy offers Save World and Source list. Look at the upper left to see which desktop is running here.")
     ("live-fork" "The fork for this session" "Same window. Select gen-011 and Reload appears beside Source list. Look for LIVE DEFINITIONS below it.")
     ("save-parent" "The copy with the fix" "Read the first two lines of the review at right. They name gen-009 and its directory. Neither number at the top changed. Cancel leaves the example there."))
    ("pixels" "bands"
     ("pixels" "Two inks" "The fourth pick lands on a single coral square at (12, 9). Read A:128 beside the swatch. The other three samples share one RGB value."))
    ("screensaver" "preview"
     ("screensaver" "Screensaver" "Horizon is running in the preview. Off disables the idle timer. Full screen still works."))
    ("lispcalc" "stack"
     ("divide" "Divide by zero" "The error appears at the foot of the window. The input still says 0, X still holds 50/3 and the paper tape still has just one entry."))
    ("hardware-rack" "mock"
     ("mixer" "Mock hardware" "Studio monitors are at 72%. Music Player has its own 85% slider. Voice Chat is silent with a level of 65%."))
    ("lispamp" "demo"
     ("deck" "Demo deck" "MOCK identifies the source. The deck is paused 2 minutes and 47 seconds into a simulated track."))
    ("quota" "reset"
     ("quota-before" "Before reset" "Short has 12% and Long has 67% left. Reserve shows zero. Which value reached the panel ring?")
     ("quota-after" "61 seconds later" "Short now shows 100%. The ring takes 67% from Long and the label warns that the sample is stale. No new data arrived."))
    ("switchyard" "cedar"
     ("cedar" "Three status words" "On this invented fleet, the host name contains lab. Follow the same device into Leases.")
     ("leases-filtered" "Where did Cedar go?" "The Filter field still contains LaB. It hides both rows on this tab.")
     ("leases" "Filter cleared" "Cedar is held by Team Blue. Pocket has a suspect lease. Neither row is an invitation to connect."))
    ("switchyard" "offline"
     ("lease-read" "A failed read" "The two rows look just like the previous sample. The line below them says they came from the last successful read."))
    ("services" "find"
     ("failed" "One failed service" "On the mock machine Syncthing is enabled. Its process ID is missing. The last log line ties the failed starts to fault 1."))
    ("services" "ack"
     ("pending" "Before Mark Failed" "The simulated supervisor has one decision pending. Note the 1 FAIL in the top strip.")
     ("acknowledged" "After Mark Failed" "The pending list is empty. The top strip still says 1 FAIL."))
    ("hacker-news" "matches"
     ("matched-news" "One article, two discussions" "The feed and both submissions point to the same compiler article. Switch to HN to return to willow’s folded reply."))
    ("hacker-news" "lemmy"
     ("lemmy" "Reading through a second server" "North supplies the replies to a post from the radio community. Add to Inbox keeps a local copy."))
    ("hacker-news" "mastodon"
     ("mastodon" "Who wrote the post?" "Lee boosted Mira’s post. Browse account opens Mira’s public posts. Ben’s reply stays behind its warning until you select it and choose Show reply."))
    ("hacker-news" "previews"
     ("folio-previews" "Pine Ridge offline" "The illustration and its description come with Folio. Use Previews at the foot of the window to fold the picture or keep just the description."))
    ("hacker-news" "accounts"
     ("folio-accounts" "Choose a reading account" "Connect a personal list or check how a service handles sign-in. Close returns to the article."))
    ("hacker-news" "gopher-art"
     ("gopher-art" "Chate Radio at sunset" "In Fit the whole 80-column picture is visible. The two links below the tower open local sample pages."))
    ("hacker-news" "identity"
     ("waiting" "Waiting for replies" "Folio has returned to the compiler story. Its earlier request cannot fill this discussion.")
     ("replies" "The current discussion" "The reply from maple is nested under willow’s question. The OP badge marks the submitter."))
    ("architecture" "cancel"
     ("paint-meter" "Paint Meter" "The Listener reports a 702 × 776 surface. Paint Meter sees 690 × 739 inside the frame. One layout, three paints and three uploads have occurred since the baseline."))
    ("chroma" "look"
     ("studio" "LAB · OAM" "Slime Arena paused on game turn 159. The selected slime is sprite 2. Read its row on the right."))
    ("chroma" "turn-yellow"
     ("palette" "Before" "MAKE · PAL with the green swatch selected. The three channels read 7, 28 and 13.")
     ("recolored" "After" "One frame after setting R5 to 31. All four slimes are yellow. The knight still uses palette 0."))
    ("studio-anatomy" "decks"
     ("studio" "LAB" "The inspector shows object attribute memory. Sprite 2 is selected.")
     ("palette" "MAKE" "The palette editor takes the right pane. The same game is paused on the left.")
     ("code" "HACK" "The starter buffer contains sample forms. The game and selection are unchanged."))
    ("chroma-game" "latch"
     ("spark" "Moving" "A lilac spark travels to the right.")
     ("miss" "Miss" "A held outside the gate. The spark is amber.")
     ("catch" "Catch" "A held in the gate. The spark is green."))
    ("studio-extension" "drawer"
     ("drawer" "Workbench" "The Slime drawer reads game turn 159 in SameBoy. Slot 2 matches the Studio selection in chapter 1."))
    ("studio-palette" "proof"
     ("ruby" "Ruby Arena" "A new build gives only sprite 2 the red palette. The other three still use green."))))

(defparameter *examples*
  '(("inside-generix" "try-desktop.sh" "try-desktop.lisp")
    ("live-lisp" "late-binding.lisp")
    ("agent-bus" "try-train.sh" "train.lisp")
    ("two-writers" "try-writers.py" "two-writers.lisp")
    ("command-lines" "try-writers.py")
    ("login" "login-trace.lisp")
    ("architecture" "paint-meter.lisp")
    ("plugins" "paint-meter.lisp")
    ("ui-toolkit" "paint-meter.lisp")
    ("studio-anatomy" "window-tour.lisp" "load-studio.lisp")
    ("chroma-cartridge" "latch.chroma.lisp")
    ("chroma-game" "latch.chroma.lisp")
    ("studio-live" "latch.chroma.lisp")
    ("studio-automation" "studio_probe.py")
    ("studio-extension" "inspect-slimes.lisp")
    ("studio-design" "two-windows.lisp" "load-studio.lisp")))

(defun examples-for (id) (cdr (assoc id *examples* :test #'equal)))

(defparameter *studio-ui* "apps/gbc-studio/studio-ui.lisp")

(defun constructor-line (lines id)
  ;; The widget registry is local to the constructor. Match a complete keyword
  ;; in a construction form, skipping earlier lookups and later callbacks.
  (let* ((key (concatenate 'string ":" id))
         (hits (loop for line in lines for n from 1
                     when (and (member key (uiop:split-string line :separator " ()") :test #'equalp)
                               (some (lambda (marker) (search marker line :test #'char-equal))
                                     '(":id " "(btn " "(chroma-tab " "(hack-tab " ":commit-bar-id ")))
                       collect n)))
    (unless (= 1 (length hits)) (error "Check widget ~A in ~A. Found lines ~S" key *studio-ui* hits))
    (first hits)))

(defun captured-widgets ()
  "Read the widget bounds recorded by tests/window.lisp with the three Studio views."
  (let ((lines (uiop:read-file-lines (merge-pathnames *studio-ui* *generix*) :external-format :utf-8)))
    (map 'vector
         (lambda (line)
           (destructuring-bind (view id class x y width height) (uiop:split-string line)
             (list :view view :id id :class class
                   :source (concatenate 'string "generix/" *studio-ui*)
                   :source-line (constructor-line lines id)
                   :rect (map 'vector #'parse-integer (list x y width height)))))
         (uiop:read-file-lines (at-root "examples/figures/widgets.txt")))))

(defun figure-specs (id anchor)
  (cddr (find-if (lambda (row)
                   (and (equal (first row) id) (equal (second row) anchor)))
                 *figures*)))

(defun check-figures (pages)
  (dolist (group *figures*)
    (let ((page (find (first group) pages :key #'page-id :test #'equal)))
      (when (and page (not (page-has-anchor-p page (second group))))
        (error "Figure needs anchor ~A#~A" (first group) (second group))))))

(defun bundled-files (pages)
  (let ((names (remove-duplicates
                (loop for page in pages append (examples-for (page-id page))) :test #'equal)))
    (map 'vector (lambda (name)
                   (list :name name
                         :text (uiop:read-file-string (at-root (concatenate 'string "examples/" name))
                                                      :external-format :utf-8)))
         names)))

(defun embed-figures (out pages)
  ;; Captures are fixed PNGs. Keep binaries out of the interchange JSON.
  (let ((seen nil))
    (write-line "<template id=\"captures\">" out)
    (dolist (group (remove-if-not (lambda (row) (find (first row) pages :key #'page-id :test #'equal))
                                  *figures*))
      (dolist (row (cddr group))
        (let ((name (first row)))
          (unless (member name seen :test #'equal)
            (push name seen)
            (let* ((path (at-root (format nil "examples/figures/~A.png" name)))
                   (encoded (uiop:run-program (list "base64" (namestring path)) :output :string)))
              (format out "<img data-name=\"~A\" alt=\"\" src=\"data:image/png;base64,~A\">~%"
                      name (remove #\Newline (remove #\Return encoded))))))))
    (write-line "</template>" out)))

(defun source-address (record)
  (let ((source (getf record :source)))
    (when source
      (multiple-value-bind (repo path) (split-first #\/ source)
        (when (and (project-key repo) path
                   (every (lambda (c) (or (alphanumericp c) (find c "/._-"))) path)
                   (not (intersection '("." ".." "") (uiop:split-string path :separator '(#\/))
                                      :test #'equal)))
          (values repo path))))))

(defun source-url (record revisions)
  (multiple-value-bind (repo path) (source-address record)
    (when repo
      (let ((sha (getf revisions (project-key repo))))
        (when (commit-id-p sha)
          (format nil "https://github.com/cl-LILAC/~a/blob/~a/~a~@[#L~D~]"
                  repo sha path (getf record :source-line)))))))

(defun short-revision (sha)
  (cond ((commit-id-p sha) (subseq sha 0 7))
        ((and sha (> (length sha) 40) (commit-id-p (subseq sha 0 40)))
         (format nil "~a+local" (subseq sha 0 7)))
        (t "local")))

(defun write-source-list (revisions out)
  (format out "<details>~%<summary>Source revisions for this edition</summary>~%~%")
  (loop for (repo sha) on revisions by #'cddr do
    (if (commit-id-p sha)
        (format out "- [~(~A~)](https://github.com/cl-LILAC/~(~A~)/tree/~A) `~A`~%" repo repo sha sha)
        (format out "- ~(~A~) · `~A` · Local sources have no pinned links.~%" repo (short-revision sha))))
  (format out "~%</details>~%~%"))

(defun md-anchor (id &optional anchor)
  (format nil "chapter-~A~@[-~A~]" id anchor))

(defun md-code (text)
  ;; The Workbench chord ends with the same character as the delimiter.
  (if (find #\` text) (format nil "`` ~A ``" text) (format nil "`~A`" text)))

(defun md-reference (ref index revision out volume)
  (let* ((kind (getf ref :kind)) (target (getf ref :target))
         (record (resolve-reference index kind target))
         (label (or (getf ref :label) (getf record :label) target)))
    (cond
      ((equal kind "anchor"))
      ((equal kind "link")
       (let ((destination (getf record :volume)))
         (format out "[~A](~A#~A)" label
                 (if (equal volume destination) ""
                     (getf (volume-by-id destination) :output))
                 (md-anchor (getf record :page) (getf record :anchor)))))
      (t
       (let ((url (source-url record revision))
             (show (if (and (not (getf ref :label)) (not (equal "app" kind)))
                       (md-code label) label)))
         (if url (format out "[~A](~A)" show url) (write-string show out)))))))

(defun write-images (id anchor seen out)
  (dolist (fig (figure-specs id anchor))
    (destructuring-bind (name title caption) fig
      (unless (gethash name seen)
        (setf (gethash name seen) t)
        (format out "~%![~A](../examples/figures/~A.png)~%~%*~A~A ~A*~%" caption name title
                (if (find (char title (1- (length title))) ".!?…") "" ".") caption)))))

(defun write-widget-links (widgets revision out)
  (let ((entries (remove-duplicates (coerce widgets 'list) :key (lambda (w) (getf w :id))
                                    :test #'equal :from-end t)))
    (format out "~%Open the Lisp that creates each control in this window.~%~%")
    (format out "| Widget ID | Class in the capture |~%| --- | --- |~%")
    (dolist (widget entries)
      (let ((url (source-url widget revision)) (id (getf widget :id)))
        (format out "| ~A | `~A` |~%"
                (if url (format nil "[`:~A`](~A)" id url) (format nil "`:~A`" id))
                (getf widget :class))))))

(defun verification-state (page sources &optional index)
  "Check every recorded revision and require one for each project cited."
  (let* ((recorded (field page "verified"))
         (pins (when recorded (cdr (page-tokens recorded))))
         (refs (append (mapcar #'cover-ref (covers page)) (getf page :refs)))
         (required
           (cons "generix"
                 (loop for ref in refs
                       for kind = (getf ref :kind)
                       for target = (getf ref :target)
                       for path = (cond ((equal "file" kind) target)
                                        (index (getf (resolve-reference index kind target) :source)))
                       when path collect (split-first #\/ path)))))
    (cond ((null recorded) :unverified)
          ((and (subsetp required (mapcar (lambda (token) (split-first #\@ token)) pins)
                         :test #'equal)
                (loop for token in pins
                      always (multiple-value-bind (repo short) (split-first #\@ token)
                               (let ((sha (getf sources (project-key repo))))
                                 (and (commit-id-p sha) short (>= (length short) 7)
                                      (starts-with short sha)))))) :current)
          (t :changed))))

(defun stock-shortcuts (snapshot)
  "One row per command and argument, preserving all equivalent chords."
  (coerce
   (sort (loop for r in (getf snapshot :records)
               when (and (equal "key" (getf r :kind)) (getf r :chords))
                 collect (list :kind "key" :target (getf r :name) :label (getf r :call)
                               :doc (getf r :doc) :owner (getf r :owner)
                               :source (getf r :source) :source-line (getf r :source-line)
                               :chords (coerce (getf r :chords) 'vector)))
         #'string< :key (lambda (r) (getf r :target))) 'vector))

(defun write-shortcuts (rows revision out)
  (format out "~%<details>~%<summary>Show ~D stock combinations, grouped by command and argument</summary>~%~%"
          (loop for row across rows sum (length (getf row :chords))))
  (format out "| Command and argument | Default keys |~%| --- | --- |~%")
  (loop for row across rows
        for label = (getf row :label) for url = (source-url row revision) do
    (format out "| ~A | ~{~A~^ · ~} |~%"
            (if url (format nil "[~A](~A)" (md-code label) url) (md-code label))
            (loop for chord across (getf row :chords)
                  collect (md-code chord))))
  (format out "~%</details>~%"))

(defun write-chapter (page number index revision widgets shortcuts seen out)
  (let ((id (page-id page)))
    (format out "~%---~%~%<a id=\"~A\"></a>~%~%## ~2,'0D · ~A~%~%"
            (md-anchor id) number (field page "title"))
    (unless (eq :current (verification-state page revision index))
      (format out "> **Needs review.** Last checked against ~A. This preview uses different or uncommitted sources.~%~%"
              (or (field page "verified") "no recorded version")))
    (when (examples-for id)
      (format out "~{[`~A`](../examples/~A)~^ · ~}~%~%"
              (loop for file in (examples-for id) append (list file file))))
    (dolist (line (member-if-not (lambda (line)
                                   (or (eq (getf line :kind) :blank)
                                       (starts-with "# " (getf line :text))))
                                 (getf page :lines)))
      (let* ((text (getf line :text))
             (heading (eq (getf line :kind) :heading))
             (anchors (loop for r in (getf page :refs)
                            when (and (= (getf line :line) (getf r :line))
                                      (equal "anchor" (getf r :kind)))
                              collect (getf r :target))))
        (dolist (a anchors)
          (format out "<a id=\"~A\"></a>~%~%" (md-anchor id a)))
        (cond
          ((eq (getf line :kind) :fence)
           (write-line (subseq text 0 (position #\Space text)) out))
          (t
           (when heading (write-char #\# out))
           (let ((body (with-output-to-string (s)
                         (map-inline (lambda (part ref)
                                       (if ref (md-reference ref index revision s (getf page :volume))
                                           (write-string part s)))
                                     page line))))
             (write-line (if anchors (string-right-trim " " body) body) out))))
        (dolist (a anchors)
          (write-images id a seen out)
          (when (and (equal id "bindings") (equal a "stock"))
            (write-shortcuts shortcuts revision out))
          (when (and (equal id "studio-anatomy") (equal a "decks"))
            (format out "~%Compare [LAB](../examples/figures/studio.png), [MAKE](../examples/figures/palette.png) and [HACK](../examples/figures/code.png) with the game paused on the same frame.~%"))
          (when (and (equal id "studio-anatomy") (equal a "controls"))
            (write-widget-links widgets revision out)))))
    (format out "~%[Back to contents](#contents)~%")))

(defun write-book (volume pages index snapshot widgets)
  "Produce a GitHub edition next to the offline edition, from the same checked pages."
  (let ((revision (getf snapshot :sources))
        (seen (make-hash-table :test 'equal)))
    (write-atomically (at-root (concatenate 'string "build/" (getf volume :output)))
      (lambda (out)
        (format out "<!-- Generated from pages/ by make preview. Edit the chapter sources. -->~%~%")
        (format out "# ~A~%~%" (getf volume :title))
        (format out "Generix Handbook · Draft · Generix `~A`" (short-revision (getf revision :generix)))
        (when (equal "desktop" (getf volume :id))
          (format out " · LILAC OS `~A`" (subseq (getf revision :lilac-os) 0 7)))
        (format out "~%~%")
        (write-source-list revision out)
        (format out "~A " (getf volume :intro))
        (format out "Each chapter begins at the controls. **Under the hood** follows the Lisp. **System design** asks where the behavior belongs.~%~%")
        (format out "[Download the searchable offline edition](https://github.com/cl-LILAC/generix-handbook/raw/refs/heads/main/examples/~A.html) · [Setup and verification](../CONTRIBUTING.md)~%~%## Contents~%~%"
                (if (equal (getf volume :id) "chroma") "chroma" "handbook"))
        (loop for p in pages for i from 1 do
          (format out "~D. [~A](#~A) — ~A~%" i (field p "title")
                  (md-anchor (page-id p)) (field p "precis")))
        (let ((shortcuts (stock-shortcuts snapshot)))
          (loop for p in pages for i from 1 do
            (write-chapter p i index revision widgets shortcuts seen out)))))))
