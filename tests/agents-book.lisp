(in-package #:generix-handbook)

(defpackage #:generix-handbook.agents-test
  (:use #:cl)
  (:local-nicknames (#:c #:cl-side2) (#:s #:generix.side2) (#:mc #:generix.side2-ui)))

(in-package #:generix-handbook.agents-test)

(defun check-snippet (page language text)
  ;; Compare reviewed fixtures as strings. No reader or evaluator on book text.
  (let ((src (uiop:read-file-string
              (generix-handbook::at-root (format nil "pages/agents/~A.md" page)))))
    (assert (search (format nil "~%```~A~%~A~%```~%" language text) src))))

(defun check-outcomes ()
  (check-snippet "cl-side2" "lisp"
                 "(let* ((wire (cl-side2:make-mock-transport))
       (client (cl-side2:make-client :transport wire))
       (outcome :waiting))
  (cl-side2:client-connect client)
  (cl-side2:client-poll client)
  (cl-side2:send-input client 41 \"x\"
    :on-error (lambda (e)
                (setf outcome (cl-side2:side2-rpc-error-outcome e))))
  (cl-side2:mock-transport-inject-close wire)
  (cl-side2:client-poll client)
  outcome)")
  (dolist (early '(nil t))
    (let* ((wire (c:make-mock-transport))
           (client (c:make-client :transport wire))
           (errors nil))
      (c:client-connect client)
      (c:client-poll client)
      (flet ((drop-link ()
               (c:mock-transport-inject-close wire)
               (c:client-poll client)))
        (when early (drop-link))
        (c:send-input client 41 "x"
                      :on-error (lambda (e) (push (c:side2-rpc-error-outcome e) errors)))
        (unless early (drop-link)))
      (assert (equal errors (if early '(:not-sent) '(:outcome-unknown))))
      (assert (zerop (c:client-pending-count client)))
      (assert (= (if early 0 1) (length (c:mock-transport-sent-messages wire))))
      (c:mock-transport-clear-sent wire)
      (c:client-connect client)
      (c:client-poll client)
      (assert (null (c:mock-transport-pop-sent wire))))))

(defun workspace (sid rev)
  (c:jhash "workspace_rev" rev "active_space_id" "2"
           "spaces" (vector (c:jhash "space_id" "2" "name" "lamp-test"
                                     "active_tab_id" "3" "tab_order" #("3")))
           "tabs" (vector (c:jhash "tab_id" "3" "space_id" "2" "title" "shell"
                                   "shells" (vector (c:jhash "kind" "terminal" "session_id" sid))))))

(defun welcome ()
  (c:jhash "type" "welcome" "protocol" "side2.v2" "epoch" "9" "cursor" "1"
           "peer_id" "hub" "daemon_id" "9007199254740993" "capabilities" #("stream_id")
           "workspace" (workspace "41" "61")
           "terminals" (vector (c:jhash "session_id" "41" "alive" :true "cols" 80 "rows" 24)
                               (c:jhash "session_id" "42" "alive" :true "cols" 80 "rows" 24))))

(defun deliver (wire client message)
  (c:mock-transport-inject-text wire (c:json-stringify message))
  (c:client-poll client))

(defun next-request (wire method)
  (let ((req (c:json-parse (cdr (c:mock-transport-pop-sent wire)))))
    (assert (equal method (c:jget req "type")))
    req))

(defun check-rename (wire client tab)
  (check-snippet "two-writers" "text" "A and B read Index at the same revision.
B updates from Index. revision_conflict leaves Proof.
B sends only a rename. Plate wins.
A renames the space. Same tab, new revision, another conflict.
A fresh reader sees Cover. No terminal sessions.")
  ;; The same live tab survived a workspace change. A bar opened on the old
  ;; revision still refuses it. No UI session, daemon or shell is needed here.
  (let ((app (allocate-instance (find-class 'mc::mission-control-app)))
        (bar (make-instance 'mc::side2-rename-bar :visible-p t)))
    (setf (mc::rename-bar-target bar) tab (mc::rename-bar-revision bar) 61)
    (assert (equal "RENAME TAB:" (mc::%rename-target-kind-label tab)))
    (assert (not (mc::current-rename-target app bar)))
    (assert (equal "Workspace changed. Reopen Rename to verify the target."
                   (mc::layout-note app)))
    (setf (mc::rename-bar-revision bar) 62)
    (assert (eq tab (mc::current-rename-target app bar)))
    (c:mock-transport-clear-sent wire)
    (mc:side2-rename-object tab "Plate")
    (let* ((sent (next-request wire "tab.update"))
           (nodes (c:jget sent "nodes")))
      (assert (equal "3" (c:jget sent "tab_id")))
      (assert (equal "Plate" (c:jget sent "title")))
      (assert (equal "62" (c:jget sent "workspace_rev")))
      (assert (= 1 (length nodes)))
      (assert (= 0 (c:jget (aref nodes 0) "origin"))))
    (c:rename-tab client 3 "Plate")
    (let ((sent (next-request wire "tab.rename")))
      (assert (equal "3" (c:jget sent "tab_id")))
      (assert (equal "Plate" (c:jget sent "title")))
      (assert (not (nth-value 1 (gethash "workspace_rev" sent))))
      (assert (not (nth-value 1 (gethash "nodes" sent)))))))

(defun check-projection ()
  (let* ((wire (c:make-mock-transport))
         (ep (make-instance 's::side2-cl-endpoint :socket-path "mock" :cl-transport wire))
         (client (c:make-client :transport wire :single-peer-p t
                                :event-hook (lambda (kind obj) (s::%cl-handle-event ep kind obj)))))
    (setf (s::cl-endpoint-client ep) client
          s::*endpoints* (list ep))
    (c:client-connect client)
    (c:client-poll client)
    (assert (eq :connecting (s:endpoint-state ep)))
    (deliver wire client (welcome))
    (assert (eq :connected (s:endpoint-state ep)))
    (check-snippet "cl-side2" "lisp" "(mapcar #'generix.side2:endpoint-counters (generix.side2:side2-endpoints))")
    (assert (equal '((:connect-attempts 0 :decode-faults 0))
                   (mapcar #'s:endpoint-counters (s:side2-endpoints))))
    (let* ((daemon (s:endpoint-daemon ep))
           (space (s:side2-daemon-active-space daemon))
           (tab (s:side2-space-active-tab space))
           (before (s::side2-tab-active-pane tab))
           (term (s:side2-find-terminal daemon 41)))
      (assert (= 9007199254740993 (s:side2-daemon-id daemon)))
      (assert (= 8 (s::side2-daemon-version daemon)))
      (assert (= 61 (s::side2-daemon-workspace-rev daemon)))
      (assert (eq term (s:side2-pane-terminal before)))
      (deliver wire client
               (c:jhash "type" "event" "event" "workspace.updated" "epoch" "9"
                        "cursor" "5" "payload" (workspace "42" "62")))
      (assert (eq tab (s:side2-find-tab daemon 3)))
      (assert (= 62 (s::side2-daemon-workspace-rev daemon)))
      (assert (= 42 (s::side2-tab-active-session-id tab)))
      (assert (not (s::side2-object-current-p before)))
      (assert (not (s::side2-close-shell before)))
      (check-rename wire client tab)
      (deliver wire client
               (c:jhash "type" "event" "event" "terminal.detached" "epoch" "9" "cursor" "6"
                        "payload" (c:jhash "session_id" "41" "alive" :true)))
      (assert (eq term (s:side2-find-terminal daemon 41)))
      (assert (eq :detached (s::side2-terminal-lifecycle term)))
      (assert (s:side2-terminal-alive-p term))
      ;; Mismatched epoch never projects its payload. The scalar event cursor
      ;; above jumped from 1 to 5 without a replay-gap signal.
      (assert (not (c:client-needs-resync-p client)))
      (deliver wire client
               (c:jhash "type" "event" "event" "terminal.exited" "epoch" "10" "cursor" "7"
                        "payload" (c:jhash "session_id" "41" "alive" :false)))
      (assert (eq :epoch-mismatch (c:client-resync-reason client)))
      (assert (s:side2-terminal-alive-p term))
      (assert (= 6 (c:fleet-cursor (c:client-fleet client)))))
    (c:mock-transport-clear-sent wire)
    (let* ((reply nil)
           (done (lambda (val problem) (setf reply (list val problem)))))
      (s::side2-create-space ep "lamp-test" :continuation done)
      (let ((req (next-request wire "space.create")))
        (deliver wire client (c:jhash "type" "response" "id" (c:jget req "id") "ok" :true
                                      "payload" (c:jhash "space_id" "93"))))
      (let ((req (next-request wire "workspace.get")))
        (deliver wire client (c:jhash "type" "response" "id" (c:jget req "id") "ok" :false
                                      "error" (c:jhash "code" "io" "message" "no readback"))))
      (assert (equal '(:committed "Saved. Refresh pending.") reply))
      (s::side2-create-space ep "lamp-test" :continuation done)
      (next-request wire "workspace.get")
      (assert (null (c:mock-transport-pop-sent wire))))
    (check-snippet "fleet" "lisp" "(mapcar #'generix.side2:fleet-peer-state (generix.side2:side2-fleet-peers))")
    (let ((child (make-instance 's:side2-fleet-endpoint :socket-path "mock" :name "lamp"
                                :parent ep :peer-id "lamp" :peer-state :reconnecting
                                :peer-error "unreachable")))
      (setf (s:endpoint-state child) :connected (s:endpoint-synced-p child) t
            (s::endpoint-capabilities ep) s::+wire-cap-fleet-mesh+
            (s::endpoint-fleet-peers ep)
            (list (make-instance 's::side2-fleet-peer :id "lamp" :state :reconnecting)))
      (assert (equal '(:reconnecting) (mapcar #'s:fleet-peer-state (s:side2-fleet-peers))))
      (assert (equal "MESH" (mc::host-state child)))
      (assert (search "mesh reconnecting" (mc::host-detail child)))
      ;; Observe the outgoing command on the mock only. No success response
      ;; or automatic discovery, saved hosts or SSH processes.
      (s::side2-disconnect-remote-host child)
      (assert (equal "lamp" (c:jget (next-request wire "fleet.peer.remove") "peer_id"))))
    (c:mock-transport-inject-close wire)
    (c:client-poll client)
    (assert (eq :disconnected (s:endpoint-state ep)))
    (assert (not (s:endpoint-synced-p ep)))))

(defun frame (tag text)
  ;; A daemon with stream_id support appends the little-endian request ID.
  (let* ((raw (c:encode-s2f2-frame :session-id 41 :cols 12 :rows 1
                                   :dirty-rows (list (cons 0 (list (list :text text))))))
         (n (length raw))
         (buf (make-array (+ n 8) :element-type '(unsigned-byte 8))))
    (replace buf raw)
    (setf (aref buf 4) (logior 8 (aref buf 4)))
    (dotimes (i 8) (setf (aref buf (+ n i)) (ldb (byte 8 (* 8 i)) tag)))
    buf))

(defun check-routes ()
  ;; Two hosts with the same terminal number on one shared connection.
  (let* ((wire (c:make-mock-transport))
         (client (c:make-client :transport wire))
         (fleet (c:client-fleet client)))
    (c:client-connect client)
    (deliver wire client (welcome))
    (deliver wire client (c:jhash "type" "event" "event" "terminal.created" "host" "lamp"
                                  "payload" (c:jhash "session_id" "41" "alive" :true)))
    (labels ((attach (peer)
               (let* ((id (c:attach-terminal client 41 :binary-frames-p t :peer-id peer))
                      (req (next-request wire "terminal.attach")))
                 (assert (equal peer (c:jget req "host")))
                 (assert (equal id (c:jget req "stream_id")))
                 (assert (null (c:jget req "cols")))
                 (parse-integer id)))
             (row (peer)
               (c:grid-row-text (c:session-grid (c:fleet-find-session fleet 41 :peer-id peer)) 0))
             (paint (tag text)
               (c:mock-transport-inject-binary wire (frame tag text))
               (c:client-poll client)))
      (let ((hub (attach "hub")) (lamp (attach "lamp")))
        (paint lamp "remote")
        (paint hub "local")
        (assert (equal "local" (row "hub")))
        (assert (equal "remote" (row "lamp")))
        (c:detach-terminal client 41 :peer-id "lamp")
        (next-request wire "terminal.detach")
        (let ((new (attach "lamp")))
          (paint new "fresh")
          (paint lamp "late")
          (assert (equal "fresh" (row "lamp")))
          (assert (equal "local" (row "hub")))))))
  ;; Dedicated peer clients must not inherit the hub's same-numbered shell.
  (let* ((wire (c:make-mock-transport))
         (client (c:make-client :target-peer "lamp" :transport wire))
         (fleet (c:client-fleet client)))
    (c:client-connect client)
    (deliver wire client (welcome))
    (assert (null (c:fleet-list-sessions fleet)))
    (assert (null (c:fleet-list-tabs fleet)))
    (dolist (peer '("hub" "lamp"))
      (deliver wire client (c:jhash "type" "event" "event" "terminal.created" "host" peer
                                    "payload" (c:jhash "session_id" "41" "alive" :true))))
    (assert (= 1 (length (c:fleet-list-sessions fleet))))
    (assert (c:fleet-find-session fleet 41 :peer-id "lamp"))
    (assert (null (c:fleet-find-session fleet 41 :peer-id "hub")))
    (c:get-workspace client)
    (assert (equal "lamp" (c:jget (next-request wire "workspace.get") "host"))))
  ;; The synchronous refusal Cadrlet distinguishes from an interrupted write.
  (let* ((wire (c:make-mock-transport :max-send-bytes 1))
         (client (c:make-client :transport wire)))
    (c:client-connect client)
    (c:client-poll client)
    (assert (handler-case (progn (c:send-input client 41 "held") nil)
              (c:side2-backpressure-error () t)))
    (assert (zerop (c:client-pending-count client)))
    (assert (null (c:mock-transport-pop-sent wire)))))

(defun check-prompt-address ()
  ;; Two daemons have session 41 and can issue the same prompt number.
  ;; The status dot and the terminal prompt lookup must agree on the owner.
  (let* ((a (make-instance 's::side2-cl-endpoint :name "one" :socket-path "mock-a"))
         (b (make-instance 's::side2-cl-endpoint :name "two" :socket-path "mock-b"))
         (s::*endpoints* (list a b))
         (one (make-instance 's:side2-daemon :endpoint a :id 1))
         (two (make-instance 's:side2-daemon :endpoint b :id 2))
         (term (make-instance 's:side2-terminal :daemon two :id 41))
         (prompt (make-instance 's:side2-prompt :daemon one :id 7 :epoch 2))
         (mc::*next-terminal-view-id* 0)
         (app (allocate-instance (find-class 'mc::mission-control-app))))
    (shared-initialize app t)
    (setf (s:endpoint-state a) :connected (s:endpoint-state b) :connected
          (s:endpoint-daemon a) one (s:endpoint-daemon b) two
          (s:side2-prompt-session-id prompt) 41
          (s:side2-prompt-question prompt) "Only on host one"
          (s:side2-prompt-options prompt) '("Example")
          (s:side2-daemon-prompts one) (list prompt)
          (s:side2-daemon-terminals two) (list term)
          (mc::term-terminal (mc::control app 'mc::ui-side2-terminal :terminal-view)) term)
    (let ((bar (mc::control app 'generix.ui:ui-vstack :chat-prompt-bar)))
      (assert (not (mc::%terminal-has-open-prompt-p term)))
      (mc::refresh-chat-prompt-bar app)
      (assert (not (generix.ui:ui-visible-p bar)))
      (let ((local (make-instance 's:side2-prompt :daemon two :id 7 :epoch 2)))
        (setf (s:side2-prompt-session-id local) 41
              (s:side2-prompt-question local) "Only on host two"
              (s:side2-prompt-options local) '("Example")
              (s:side2-daemon-prompts two) (list local))
        (assert (mc::%terminal-has-open-prompt-p term))
        (mc::refresh-chat-prompt-bar app)
        (assert (eq local (mc::chat-current-prompt app)))
        (assert (equal "Only on host two" (s:side2-prompt-question (mc::chat-current-prompt app))))
        (assert (eq :unified (mc::chat-prompt-key app)))
        (assert (not (generix.ui:ui-visible-p bar)))
        (setf (s:side2-daemon-prompts two) nil)
        (assert (null (mc::chat-current-prompt app)))
        (mc::refresh-chat-prompt-bar app)
        (assert (not (generix.ui:ui-visible-p bar)))))))

(defun check-all ()
  ;; Isolate all projections and hooks. No discovery, saved hosts, native grid
  ;; library, real transport or full app initialisation participates in the fixture.
  (let ((s::*endpoints* nil) (s::*remote-hosts* nil) (s::*forwarded-endpoints* nil)
        (s::*daemons* (make-hash-table)) (s::*model-generation* 0)
        (s::*hook-table* (make-array (length s::*hook-events*) :initial-element nil))
        (s:*side2-event-hook* nil) (s::*side2-pane-name-hook* nil)
        (s::*side2-terminal-unread-cleared-hook* nil)
        (s::*side2-auto-bind-fleet-peers-p* nil) (s::*side2-sync-activities-p* nil))
    (check-snippet "fleet" "lisp"
                   "(mapcar #'generix.side2:side2-space-activity-name '(\"Lamp test\" \"lamp-test\"))")
    (assert (equal '(:lamp-test :lamp-test)
                   (mapcar #'s:side2-space-activity-name '("Lamp test" "lamp-test"))))
    (assert (equal '(:shell "lamp") (multiple-value-list (mc::%finder-parse-query "$lamp" :all))))
    (assert (equal '(:tab "lamp") (multiple-value-list (mc::%finder-parse-query "#lamp" :all))))
    (assert (equal '(:host "#lamp") (multiple-value-list (mc::%finder-parse-query "#lamp" :host))))
    (check-outcomes)
    (check-projection)
    (check-routes)
    (check-prompt-address)
    (format t "~&SIDE2 mock link, workspace, receipt, peer routing, grid and input outcomes checked.~%")
    t))

(in-package #:generix-handbook)

(defun run-agents-book-tests ()
  "Replay SIDE2 chapter fixtures using the shared client and Generix projection."
  ;; Never spawn a terminal or consult the user's environment.
  (let ((generix.protocol::*settings* (make-hash-table :test #'eq))
        (generix.protocol:*setting-change-hook* nil))
    (generix.protocol::%register-setting :terminal-command 'string "alacritty" "" nil)
    (assert (equal '("alacritty") (generix.protocol:terminal-command-argv)))
    (setf (generix.protocol:setting-value :terminal-command) " foot -T Lamp ")
    (assert (equal '("foot -T Lamp") (generix.protocol:terminal-command-argv))))
  (generix-handbook.agents-test::check-all))
