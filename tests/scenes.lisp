;;;; Loaded by tests/workspace.lisp in the private HOME created by workspace.sh.
;;;; The pictures come from the real compositor. Providers and histories are fixtures.
(in-package #:handbook.workspace)

(dolist (name '("pixels" "quota" "switchyard" "epoch"))
  (load (generix-handbook::at-root (format nil "tests/~A.lisp" name))))

(defpackage #:handbook.scenes
  (:use #:cl #:generix.ui #:generix.windows #:generix.protocol #:generix.session)
  (:import-from #:handbook.workspace #:advance #:capture #:press #:click-node)
  (:local-nicknames (#:book #:generix-handbook) (#:wb #:generix.workbench)
                    (#:sy #:generix.switchyard-app) (#:hn #:generix.folio-hn)
                    (#:f #:generix.smallweb)
                    (#:sm #:generix.service-manager) (#:q #:generix.ai-quota)
                    (#:calc #:generix.lispcalc) (#:epoch #:generix.epoch)))
(in-package #:handbook.scenes)

(defun picture (session name)
  (assert (some #'native-window-live-p (session-native-windows session)))
  (capture session name)
  (format t "~&[PASS] ~A~%" name))

(defun close-shot (session win)
  (when (native-window-live-p win)
    (invoke-command 'close-window (window-entry win))
    (advance session 3))
  (assert (not (native-window-live-p win))))

(defun call-with-window (session app id visit)
  (let ((win (make-native-lisp-window (session-engine session) app :app-id id)))
    (unwind-protect
         (progn
           (push win (session-native-windows session))
           (assert (reveal-window win))
           (advance session 6)
           (funcall visit win))
      (close-shot session win))))

(defun show (session app id &optional (name id))
  (call-with-window session app id (lambda (win) (declare (ignore win)) (picture session name))))

(defun measurements (session)
  (let* ((app (make-instance 'generix.image-studio:image-viewer-app :image (book::handbook-pixels-image))))
    (call-with-window
     session app "image-viewer"
     (lambda (win)
       (book::prepare-pixels-shot app)
       (setf (native-window-dirty-p win) t)
       (assert (= 4 (length (generix.image-studio::viewer-swatches app))))
       (picture session "pixels"))))
  (let ((app (make-instance 'calc:lispcalc-app)))
    (assert (eql 50/3 (calc:calc-submit app "1000/60")))
    (calc::toggle-rpn app)
    (calc::set-input app "0")
    (assert (null (calc::operate app :/)))
    (assert (equal '(50/3) (calc:calc-stack app)))
    (show session app "lispcalc" "divide"))
  (let ((mock (make-instance 'generix.hardware-rack:mock-hardware-backend)))
    (show session (make-instance 'generix.hardware-rack:hardware-rack-app :backend mock)
          "hardware-rack" "mixer"))
  (let ((win (generix.lispamp:open-lispamp
              :backend (make-instance 'generix.lispamp:mock-audio-deck-backend
                                      :playing-p nil :clock (constantly 0)))))
    (unwind-protect (picture session "deck") (close-shot session win))))

(defun counters (session)
  (let* ((provider (make-instance 'q:ai-quota-provider :id "codex" :name "Codex"))
         (q::*providers* (list provider))
         (q::*quota-windows* nil)
         (q:*stale-seconds* 7200)
         (q::*blink-lit* nil)
         (q::*snapshot-message* "Collector snapshot"))
    (q::install-snapshot (q:parse-json (book::quota-sample-data)))
    (q::update-provider provider 8199)
    (let ((app (make-instance 'q:ai-quota-app)))
      (call-with-window
       session app "ai-quota"
       (lambda (win)
         (declare (ignore win))
         (picture session "quota-before")
         (q::update-provider provider 8260)
         (q::update-quota-view app)
         (advance session)
         (picture session "quota-after")))))
  (book::call-with-switchyard-fixture
   (lambda (app)
     (call-with-window
      session app "switchyard-desk"
      (lambda (win)
        (declare (ignore win))
        (picture session "cedar")
        (setf (ui-value (sy::desk-filter-input app)) "LaB"
              (ui-selected-index (sy::desk-tabs app)) 1)
        (assert (null (ui-rows (second (sy::desk-tables app)))))
        (picture session "leases-filtered")
        (setf (ui-value (sy::desk-filter-input app)) "")
        (assert (= 2 (length (ui-rows (second (sy::desk-tables app))))))
        (picture session "leases")))))
  (book::call-with-switchyard-fixture
   (lambda (app) (show session app "switchyard-desk" "lease-read"))
   :tab 1 :failed-leases t))

(defun supervisor (session)
  (let* ((backend (sm:detect-service-backend :prefer :mock))
         (app (make-instance 'sm:service-manager-app :backend backend :backend-choice :mock)))
    (assert (eq :mock (sm:svc-backend-kind backend)))
    (call-with-window
     session app "service-manager"
     (lambda (win)
       (declare (ignore win))
       (sm:svc-app-select-filter app :failed)
       (let ((failed (sm:svc-app-filtered-services app)))
         (assert (equal '("syncthing") (mapcar #'sm:service-name failed)))
         (sm:svc-app-select-service app (first failed)))
       (picture session "failed")
       (sm:svc-app-select-tab app :faults)
       (let ((fault (first (sm:svc-app-faults app))))
         (assert (eql 1 (sm:fault-id fault)))
         (picture session "pending")
         (assert (sm:svc-app-invoke-fault-restart app :mark-failed fault)))
       (assert (null (sm:svc-app-faults app)))
       (assert (= 1 (length (sm:svc-app-filtered-services app))))
       (picture session "acknowledged"))))
  (let* ((epoch::*apps* nil)
         (app (make-instance 'epoch:epoch-app :auto-load nil :snapshot (book::epoch-inventory))))
    (epoch::show-page app :map :desktop "local-008")
    (assert (equal "local-008" (second (epoch::selection app))))
    (show session app "epoch" "epoch-map")))

(defun two-logins (session)
  ;; Keep both pictures in B. Change only the selected working copy.
  (let* ((key "LILAC_DESKTOP_GENERATION") (old (uiop:getenv key))
         (generix.world::*build-root* #p"/example/gen-011/")
         (generix.world::*latest-definition* nil)
         (generix.world::*history* nil)
         (generix.world::*pending-review* nil)
         (epoch::*apps* nil)
         (inventory
           (copy-tree
            '(:provider :world
              :status (:running "gen-010" :active "gen-011" :known-good "gen-011"
                       :os-snapshot "os-004")
              :desktops ((:id "gen-009" :scope :system :description "Old release"
                          :metadata (:origin :image))
                         (:id "gen-010" :scope :system :description "First login"
                          :running-p t :metadata (:origin :image))
                         (:id "gen-011" :scope :system :description "Current default"
                          :active-p t :known-good-p t :metadata (:origin :image)))
              :forks ((:id "gen-009" :path "/example/gen-009/")
                      (:id "gen-010" :path "/example/gen-010/")
                      (:id "gen-011" :path "/example/gen-011/"))))))
    (unwind-protect
         (progn
           (sb-posix:setenv key "gen-011" 1)
           (let ((app (make-instance 'epoch:epoch-app :snapshot inventory :auto-load nil)))
             (call-with-window
              session app "epoch"
              (lambda (win)
                (flet ((node (id) (ui-find-node (ui-app-root app) id)))
                  (loop for id in '("gen-010" "gen-011")
                        for name in '("other-fork" "live-fork")
                        do (epoch::show-page app :local :fork id)
                           (setf (native-window-dirty-p win) t)
                           (advance session 3)
                           (assert (equal "gen-011" (epoch::detail (node :running))))
                           (assert (equal "Host reports gen-010" (epoch::extra (node :running))))
                           (assert (node :world-save))
                           (assert (eq (equal id "gen-011") (not (null (node :world-reload)))))
                           (picture session name))
                  ;; Only preview the build. Leave both the host and this session alone.
                  (epoch::show-page app :local :fork "gen-009")
                  (advance session 3)
                  (click-node session win (node :world-save))
                  (let ((plan (epoch::plan-details (epoch::pending-plan app))))
                    (assert (search "gen-009" (first plan)))
                    (assert (equal "/example/gen-009/" (second plan))))
                  (picture session "save-parent")
                  (click-node session win (node :cancel))
                  (assert (null (epoch::pending-plan app))))))))
      (if old (sb-posix:setenv key old 1) (sb-posix:unsetenv key)))))

(defclass delayed-news (hn:mock-hn-backend)
  ((started :initform (sb-thread:make-semaphore) :reader news-started)
   (gate :initform (sb-thread:make-semaphore) :reader news-gate)))

(defmethod hn:hn-fetch-comments :before ((backend delayed-news) story &key max-depth max-count)
  (declare (ignore story max-depth max-count))
  (sb-thread:signal-semaphore (news-started backend))
  (assert (sb-thread:wait-on-semaphore (news-gate backend) :timeout 10)))

(defun matched-news (session app old-view settle)
  (let* ((feed "https://example.org/feed")
         (rss "<rss><channel><title>Compiler Notes</title><item><title>A notebook compiler</title><link>https://example.org/compiler</link><description>Checking each step against the interpreter.</description></item></channel></rss>")
         (docs (f:sw-decode (make-instance 'f::feed) (f::make-request :url feed) (f::make-result :data rss)))
         (post "{\"short_id\":\"demo01\",\"title\":\"How to check a small compiler\",\"url\":\"https://EXAMPLE.ORG:443/compiler\",\"score\":12,\"comment_count\":1,\"submitter_user\":\"elm\",\"tags\":[\"lisp\",\"compilers\"]")
         (thread (f::cat post ",\"comments\":[{\"short_id\":\"leaf01\",\"commenting_user\":\"cedar\",\"comment_plain\":\"Do you run the interpreter on every test case?\"}]}"))
         (http (make-instance 'f:mock-smallweb-backend
                 :responses (list (cons "https://lobste.rs/hottest.json" (f::utf8 (f::cat "[" post "}]")))
                                  (cons "https://lobste.rs/s/demo01.json" (f::utf8 thread))))))
    (f::remember (f::library-of app) feed (f::make-result :data docs))
    (hn::fold-comments app)
    (hn::open-feed app :hottest :backend (make-instance 'hn::lobsters-backend :transport http))
    (funcall settle)
    (hn::open-post app (first (hn::view-posts (f::source app))))
    (funcall settle)
    (assert (and (f::widget app :match-feed) (f::widget app :match-hn)
                 (equal "c/leaf01" (hn::view-selected (f::source app)))))
    (picture session "matched-news")
    (generix.ui::activate (f::widget app :match-hn))
    (assert (eq old-view (f::source app)))
    (assert (hn:comment-collapsed-p (hn::selected old-view)))
    (assert (and (not (f::active app)) (= 2 (length (f::calls http)))))))

(defun lemmy (session app settle)
  ;; Use the same public-only v3 wire fixtures as the native reader tests.
  (let* ((base "https://north.example.org/api/v3/")
         (dir (asdf:system-relative-pathname "generix" "tests/fixtures/folio-lemmy/v3/"))
         (http (make-instance 'f:mock-smallweb-backend :responses
                 (loop for (path file) in
                   '(("site" "site") ("community?name=mesh%40radio.example.org" "community")
                     ("post/list?community_id=19&type_=All&sort=Hot&limit=25&page=1" "listing")
                     ("post?id=42" "post") ("comment/list?post_id=42&sort=Hot&limit=50&page=1" "comments"))
                   collect (cons (f::cat base path)
                                 (f::utf8 (uiop:read-file-string (merge-pathnames (f::cat file ".json") dir))))))))
    (hn::open-lemmy app (make-instance 'hn::lemmy-backend :transport http) :community
                    :host "north.example.org" :query "!mesh@radio.example.org")
    (funcall settle)
    (hn::open-post app (first (hn::view-posts (f::source app))))
    (funcall settle)
    (assert (equal "lemmy/north.example.org/comment/11" (hn::view-selected (f::source app))))
    (assert (ui-enabled-p (f::widget app :lemmy-inbox)))
    (assert (and (not (hn::communities app)) (= 6 (length (f::calls http)))))
    (picture session "lemmy")))

(defun mastodon (session app settle)
  (let* ((base "https://north.example.org/api/v1/")
         (dir (asdf:system-relative-pathname "generix" "tests/fixtures/folio-mastodon/v1/"))
         (http (make-instance 'f:mock-smallweb-backend :responses
                 (loop for (path file) in
                   '(("timelines/public?limit=20" "timeline")
                     ("statuses/42" "status") ("statuses/42/context" "context"))
                   collect (cons (f::cat base path)
                                 (f::utf8 (uiop:read-file-string (merge-pathnames (f::cat file ".json") dir))))))))
    (hn::open-mastodon app (make-instance 'hn::mastodon-backend :transport http) :federated
                       :host "north.example.org")
    (funcall settle)
    (hn::open-post app (first (hn::view-posts (f::source app))))
    (funcall settle)
    (let ((v (f::source app)))
      (assert (equal "lee@north.example.org" (hn::boosted-by (hn::view-story v))))
      (assert (equal "CW: Loud audio" (hn::reply-display-text (fourth (hn::view-comments v))))))
    (assert (and (null (hn::mastodon-inbox app)) (= 3 (length (f::calls http)))))
    (picture session "mastodon")))

(defun news (session)
  ;; Hold the worker while navigating 5 -> 8 -> 5. The older request has
  ;; the same story ID as the current one, but a different identity.
  (let* ((f::*storage-root* (merge-pathnames "news/" (user-homedir-pathname)))
         (now (hn::hn-now-unix))
         (threads (make-hash-table))
         (stories
           (loop for id in '(5 8)
                 for title in '("Writing a Lisp compiler in a notebook" "Where the type checker goes")
                 for who in '("maple" "ash")
                 for score in '(42 18)
                 collect (hn:make-hn-story :id id :title title :by who :domain "example.org"
                                           :url (when (= id 5) "https://example.org/compiler")
                                           :score score :time (- now (* id 600))
                                           :descendants (if (= id 5) 2 0))))
         (backend (make-instance 'delayed-news :stories stories :comments threads)))
    (setf (gethash 5 threads)
          (list (hn:make-hn-comment :id 21 :story-id 5 :parent-id 5 :by "willow"
                                    :time (- now 840) :text "How did you check the output?"
                                    :kids '(22))
                (hn:make-hn-comment :id 22 :story-id 5 :parent-id 21 :by "maple"
                                    :depth 1 :op-p t :time (- now 420)
                                    :text "I kept the interpreter. Each example has to give the same answer both ways.")))
    (let* ((win (hn:open-hacker-news :backend backend))
           (app (native-window-app win)))
      (unwind-protect
           (flet ((settle ()
                    (loop repeat 200 while (f::active app) do (advance session 1))
                    (assert (null (f::active app)))))
             (settle)
             (let ((posts (hn::view-posts (f::source app))))
               (hn::open-post app (first posts))
               ;; Do not let cancellation skip the first mock fetch.
               (assert (sb-thread:wait-on-semaphore (news-started backend) :timeout 5))
               (hn::open-post app (second posts))
               (hn::open-post app (first posts)))
             (let* ((view (f::source app)) (first (f::active app)))
               (assert (= 5 (hn:story-id (hn::view-story view))))
               (sb-thread:signal-semaphore (news-gate backend))
               (loop repeat 200 while (eq first (f::active app)) do (advance session 1))
               (assert (and (f::active app) (not (eq first (f::active app)))))
               (assert (sb-thread:wait-on-semaphore (news-started backend) :timeout 5))
               (picture session "waiting")
               (assert (and (not (hn::view-loaded view)) (null (hn::view-comments view))))
               (sb-thread:signal-semaphore (news-gate backend))
               (settle)
               (assert (equal '(21 22) (mapcar #'hn:comment-id (hn::view-comments view))))
               (assert (= 21 (hn:comment-id (hn::selected view))))
               (picture session "replies")
               (matched-news session app view #'settle)
               (lemmy session app #'settle)
               (mastodon session app #'settle)
               (unless (f::demo-p app) (f::toggle-demo app))
               (f::open-row app (find "sample:chate" (f::examples app)
                                      :key #'f:document-url :test #'equal))
               (settle)
               (assert (f::widget app :gopher-display))
               (picture session "gopher-art")))
        (sb-thread:signal-semaphore (news-gate backend) 2)
        (close-shot session win)))))

(defun studio (session)
  (let* ((app (make-instance 'wb:workbench-app))
         (cmd (find-command 'wb:open-workbench-docs)))
    (call-with-window
     session app "lisp-workbench"
     (lambda (win)
       (wb::display-docs app :commands :clear-filter t)
       (let ((field (wb::widget app :docs-filter)))
         (setf (ui-value field) "open-workbench-docs")
         (wb::refresh-docs app)
         (wb::select-doc app cmd)
         (assert (ui-enabled-p (wb::widget app :doc-source)))
         (picture session "examiner")
         (click-node session win (wb::widget app :doc-handbook))
         (let* ((reader (ui-find-node (wb::widget app :reader-host) :handbook-reader))
                (place (generix.handbook::current reader)))
           (assert (eq :reference (generix.handbook::place-kind place)))
           (assert (eq cmd (ui-object (ui-find-node reader :reader-inspect))))
           (picture session "declaration"))
         (wb::display-docs app :commands)
         (wb::select-doc app cmd)
         (wb::open-doc-source app)
         (assert (equal "workbench.lisp"
                        (file-namestring (generix.editor:buffer-pathname
                                          (wb:code-buffer (wb:workbench-code app))))))
         (when (wb:drawer-open-p app) (wb:toggle-drawer app))
         (wb:workbench-split-open app :docs :direction :right)
         ;; Wait for the narrower pane to rewrap, then scroll far enough
         ;; to see both the definition and the call that opens Docs.
         (advance session)
         (let ((view (wb:workbench-code app)))
           (wb::reveal-cursor view)
           (generix.editor:buffer-scroll-by (wb:code-buffer view)
                                            (floor (wb::visible-rows view) 2)
                                            (wb::visible-rows view) (wb::wrap-cols view))
           (assert (find (generix.editor:buffer-cursor-line (wb:code-buffer view))
                         (wb::display-rows view) :key #'first))
           (ui-invalidate view))
         (ui-focus (ui-app-root app) field)
         (assert (eq :code (wb:workbench-mode app)))
         (picture session "workbench-split"))))))

(let* ((generix.sound:*sound-player-command* nil)
       (generix.settings:*auto-save-config-p* nil)
       (generix.side2-ui:*side2-auto-connect* nil)
       (wb:*switchyard-notes-provider* nil)
       (generix.session::*session-step-pollers* nil)
       (generix.session::*panel-pollers* nil)
       (session (make-workspace-session :nested-p nil :headless-p t :width 1440 :height 900
                                        :launch-inspector-p nil :launch-listener-p nil)))
  (unwind-protect
       (progn
         (setf (generix.session::next-widget-poll session) most-positive-fixnum)
         (advance session)
         (measurements session)
         (counters session)
         (supervisor session)
         (two-logins session)
         (news session)
         (studio session))
    (destroy-desktop-session session)))
