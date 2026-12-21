(in-package #:generix-handbook)

(defpackage #:generix-handbook.session-focus-test
  (:use #:cl)
  (:local-nicknames (#:bus #:generix.agent-bus) (#:proto #:generix.protocol)
                    (#:tier #:generix.tier1) (#:session #:generix.session)))

(in-package #:generix-handbook.session-focus-test)

(defun fixture-tools ()
  ;; Duplicate descriptors, including their call counters. Use the actual
  ;; registered schemas and handlers without registering anything globally.
  (let* ((source bus::*tools*)
         (bus::*tools* (bus::object)))
    (dolist (name '("sys_status" "sys_list_apps" "sys_list_windows" "sys_focus_window"))
      (let ((tool (gethash name source)))
        (bus:register-bus-tool name (bus:bus-tool-description tool)
                               (bus:bus-tool-schema tool) (bus:bus-tool-handler tool))))
    bus::*tools*))

(defun request (name &rest args)
  (let* ((params (bus::object "name" name "arguments" (apply #'bus::object args)))
         (query (bus::object "jsonrpc" "2.0" "id" 104 "method" "tools/call" "params" params))
         (response (bus:dispatch-bus-mcp-request query)))
    (assert (= 104 (gethash "id" response)))
    response))

(defun payload (name &rest args)
  (let ((result (gethash "result" (apply #'request name args))))
    (assert (eq :false (gethash "isError" result)))
    (gethash "structuredContent" result)))

(defun command-stub (name function)
  ;; Leave the global fdefinition alone. Invoke-command uses the function
  ;; slot for a descriptor whose own name has no live definition.
  (setf (gethash name proto::*commands*)
        (make-instance 'proto:command-descriptor :name (gensym) :function function)))

(defun exercise ()
  (let* ((bus::*tools* (fixture-tools))
         (bus::*agents* (bus::object)) (bus::*events* nil) (bus::*event-id* 0)
         (bus::*socket-worker* nil)
         (bus::*surface->mcp-window-id* (make-hash-table :test 'eql))
         (bus::*mcp-window-id->surface* (make-hash-table :test 'eql))
         (bus::*next-mcp-window-id* 0)
         ;; SYS_STATUS calls MERGE-QUEUE-LIST with NIL repo. Route that
         ;; lookup to the in-memory demo queue and forbid any store pathname.
         (bus::*demo-trees* t) (bus::*demo-root* nil) (bus::*demo-queue* nil)
         (bus:*merge-train-store-path* :no-file-access)
         (proto::*applications* (make-hash-table :test 'eq))
         (proto::*commands* (make-hash-table :test 'eq))
         (session:*active-session* nil)
         (log-entry (tier::make-surface-entry :active-p t :id 4294967297 :activity :dev
                                             :kind :foreign :app-id "lamp-log" :title "Lamp log"))
         (lamp (tier::make-surface-entry :active-p t :id 9223372036854775809 :activity :web
                                         :kind :native :app-id "lamp" :title "Lamp" :floating-p t))
         (gone (tier::make-surface-entry :active-p nil :title "Old Lamp"))
         (engine (tier::%make-tier1-engine
                  :layout-hook (generix.isolation:make-guarded-hook :fixture 'identity)
                  :active-activity :dev :surfaces (vector log-entry lamp gone) :surface-count 3
                  :outputs (vector (tier::make-output-entry :id 1 :width 1280 :height 800 :active-p t))
                  :output-count 1))
         (calls nil))
    (setf (tier:surface-entry-peer lamp)
          (make-instance 'generix.windows:native-lisp-window :entry lamp
                         :app (make-instance 'generix.ui:ui-window-app :title "Lamp — bench")))
    (proto::%register-application 'lamp "Lamp" :web "Sample" #'identity nil)
    (command-stub 'proto:switch-activity
                  (lambda (ws) (push ws calls) (setf (tier:engine-active-activity engine) ws)))
    (command-stub 'proto:focus-window
                  (lambda (entry)
                    (push entry calls)
                    (setf (tier:engine-focused-surface-id engine) (tier:surface-entry-id entry))))
    ;; A working dispatcher and a catalog can exist with no session.
    (assert (zerop (gethash "window_count" (payload "sys_status"))))
    (let ((apps (gethash "apps" (payload "sys_list_apps"))))
      (assert (and (= 1 (length apps)) (equal "lamp" (gethash "name" (aref apps 0))))))
    (setf session:*active-session* (make-instance 'session:desktop-session :engine engine))
    (let* ((status (payload "sys_status"))
           (rows (gethash "windows" (payload "sys_list_windows")))
           (row (aref rows 1)))
      (assert (and (equal "dev" (gethash "workspace" status))
                   (= 1 (length (gethash "outputs" status)))
                   (= 2 (gethash "window_count" status) (length rows))
                   (= 1 (length (tier:engine-list-active-surfaces engine)))))
      (assert (and (= 1 (gethash "id" (aref rows 0)))
                   (equal "Lamp log" (gethash "title" (aref rows 0)))
                   (= 2 (gethash "id" row))
                   (equal "9223372036854775809" (gethash "surface_id" row))
                   (equal "Lamp — bench" (gethash "title" row))
                   (equal "Lamp" (gethash "base_title" row))
                   (eq t (gethash "floating" row))
                   (equal "web" (gethash "workspace" row))
                   (equal "native" (gethash "kind" row))
                   (eq :false (gethash "focused" row))
                   (eq :false (gethash "shadow_realm" row)))))
    (flet ((match (text)
             (bus::%find-window-by-title text (bus::live-windows) :dev)))
      (assert (eq log-entry (match "lam")))
      (assert (eq lamp (match "LAMP")))
      (assert (eq lamp (match "bench"))))
    (let* ((before (length bus::*events*))
           (bad (request "sys_focus_window" "surface_id" "9223372036854775809")))
      (assert (= -32602 (gethash "code" (gethash "error" bad))))
      (assert (= before (length bus::*events*))))
    (let ((row (payload "sys_focus_window" "id" 2)))
      (assert (= 2 (gethash "id" row)))
      (assert (eq t (gethash "focused" row))))
    (assert (equal (list lamp :web) calls))
    (assert (= (tier:surface-entry-id lamp) (tier:engine-focused-surface-id engine)))
    (assert (equal "web" (gethash "workspace" (payload "sys_status"))))
    ;; The activity and table can still agree while focus went elsewhere.
    (command-stub 'proto:focus-window
                  (lambda (entry)
                    (push entry calls)
                    (setf (tier:engine-focused-surface-id engine) 0)))
    (let ((result (gethash "result" (request "sys_focus_window" "id" 2))))
      (assert (equal (list lamp lamp :web) calls))
      (assert (eq t (gethash "isError" result)))
      (assert (search "Window target changed" (gethash "error" (gethash "structuredContent" result)))))
    (setf (tier:surface-entry-active-p lamp) nil calls nil)
    (let* ((result (gethash "result" (request "sys_focus_window" "id" 2 "title" "Lamp log")))
           (data (gethash "structuredContent" result)))
      (assert (and (eq t (gethash "isError" result)) (equal "No matching window" (gethash "error" data))
                   (null calls) (eq :tool-call (bus:bus-event-kind (first bus::*events*))))))
    t))

(in-package #:generix-handbook)

(defun run-session-focus-tests ()
  (generix-handbook.session-focus-test::exercise))
