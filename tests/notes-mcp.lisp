(in-package #:generix-handbook)

(defpackage #:generix-handbook.notes-mcp-test
  (:use #:cl)
  (:local-nicknames (#:wb #:generix.workbench)))

(in-package #:generix-handbook.notes-mcp-test)

(defun dispatch (line)
  (generix.json:parse-json (wb:handle-workbench-mcp-json-line line)))

(defun example (line)
  ;; Dispatch only these test literals. The chapter is read as text.
  (let ((book (uiop:read-file-string (generix-handbook::at-root "pages/workbench/notes-mcp.md")
                                     :external-format :utf-8)))
    (assert (search (format nil "~%```json~%~A~%```~%" line) book))
    (dispatch line)))

(defun call-tool (name &rest args)
  (dispatch (wb::%wb-json-encode
             (wb::%wb-jobj "jsonrpc" "2.0" "id" 10 "method" "tools/call"
                           "params" (wb::%wb-jobj "name" name
                                                  "arguments" (apply #'wb::%wb-jobj args))))))

(defun payload (reply)
  (let ((result (gethash "result" reply)))
    (assert (eq :false (gethash "isError" result)))
    (gethash "structuredContent" result)))

(defun fetch (id)
  (payload (call-tool "wb_read_note" "id" id)))

(defun put-note (id text)
  (assert (eq t (gethash "ok" (payload (call-tool "wb_write_note" "id" id "content" text))))))

(defun check-mixed-list (text)
  ;; Only a Notes model and its cached rows. Skip normal app startup.
  (let* ((app (allocate-instance (find-class 'wb:workbench-app)))
         (state (make-instance 'wb::notes-state))
         (wb::*mcp-workbench-app* app)
         (wb::*live-workbenches* (make-hash-table)))
    (setf (wb::notes-model app) state
          (gethash app wb::*live-workbenches*) t
          (wb::remote-pages state)
          (list (wb::make-page :kind :switchyard :id "Bench/Run" :title "Lamp")))
    (let* ((rows (gethash "notes" (payload (call-tool "wb_list_notes" "query" "Bench/Run"))))
           (page (fetch "Bench/Run")))
      (assert (equal '("local" "switchyard") (map 'list (lambda (row) (gethash "kind" row)) rows)))
      (assert (equal "local" (gethash "kind" page)))
      (assert (equal text (gethash "content" page))))))

(defun check-all (dir)
  (let ((generix.session:*active-session* nil)
        (wb::*workbench-mcp-server* nil)
        (wb::*%wb-extra-mcp-tools* nil)
        (wb::*mcp-workbench-app* nil)
        (wb::*live-workbenches* (make-hash-table))
        (wb::*note-sources* (make-hash-table))
        (wb:*switchyard-notes-provider* nil)
        (wb:*notes-dir* dir)
        (old (format nil "# Lamp~%Count 1~%Keep λ~%"))
        (new (format nil "# Lamp~%Count 2~%Keep λ~%"))
        (archive (format nil "# Lamp~%Retired~%")))
    (let ((status (gethash "result" (call-tool "wb_status"))))
      (assert (eq t (gethash "isError" status)))
      (assert (equal "no_workbench" (gethash "code" (gethash "structuredContent" status)))))
    (put-note "Archive/Run" archive)
    (put-note "Bench/Run" old)
    (let* ((listing (payload (example "{\"jsonrpc\":\"2.0\",\"id\":1,\"method\":\"tools/call\",\"params\":{\"name\":\"wb_list_notes\",\"arguments\":{\"query\":\"lamp\"}}}")))
           (rows (gethash "notes" listing)))
      (assert (= 2 (gethash "count" listing)))
      (assert (equal '("Archive/Run" "Bench/Run") (map 'list (lambda (row) (gethash "id" row)) rows)))
      (assert (every (lambda (row) (and (equal "Lamp" (gethash "title" row))
                                       (equal "local" (gethash "kind" row)))) rows)))
    (assert (zerop (gethash "count" (payload (call-tool "wb_list_notes" "query" "Count")))))
    (let ((err (gethash "error" (example "{\"jsonrpc\":\"2.0\",\"id\":2,\"method\":\"tools/call\",\"params\":{\"name\":\"wb_read_note\",\"arguments\":{\"id\":\"Lamp\"}}}"))))
      (assert (= -32602 (gethash "code" err)))
      (assert (search "wb_list_notes" (gethash "message" err))))
    (check-mixed-list old)
    (let* ((page (payload (example "{\"jsonrpc\":\"2.0\",\"id\":3,\"method\":\"tools/call\",\"params\":{\"name\":\"wb_read_note\",\"arguments\":{\"id\":\"Bench/Run\"}}}")))
           (path (truename (merge-pathnames "Bench/Run.md" dir))))
      (assert (equal path (truename (gethash "path" page))))
      (assert (equal old (gethash "content" page)))
      (sb-posix:chmod path #o640)
      (let* ((base (wb::file-version (sb-posix:stat path) old))
             (receipt (payload (example "{\"jsonrpc\":\"2.0\",\"id\":4,\"method\":\"tools/call\",\"params\":{\"name\":\"wb_write_note\",\"arguments\":{\"id\":\"Bench/Run\",\"content\":\"# Lamp\\nCount 2\\nKeep λ\\n\"}}}"))))
        (assert (eq t (gethash "ok" receipt)))
        (assert (equal "Bench/Run" (gethash "id" receipt)))
        (assert (equal (gethash "path" page) (gethash "path" receipt)))
        (assert (= 23 (gethash "bytes" receipt)))
        (assert (= #o640 (logand #o777 (sb-posix:stat-mode (sb-posix:stat path)))))
        (assert (handler-case (progn (wb::atomic-note-save path old base) nil)
                  (error (e) (search "changed on disk" (princ-to-string e))))))
      (assert (equal new (gethash "content" (fetch "Bench/Run.md"))))
      ;; A stale client can still replace a newer page in a separate request.
      (put-note "Bench/Run" old)
      (assert (equal old (gethash "content" (fetch "Bench/Run"))))
      (put-note "Bench/Run" new))
    (put-note "Lamp" "# Hold")
    (assert (equal "Hold" (gethash "title" (fetch "Lamp"))))
    (assert (= 3 (gethash "count" (payload (call-tool "wb_list_notes" "query" "lamp")))))
    (assert (equal new (gethash "content" (fetch "Bench/Run"))))
    (assert (equal archive (gethash "content" (fetch "Archive/Run"))))
    (format t "~&Notes MCP checked duplicate titles, mixed sources, literal writes and stale saves.~%")
    t))

(in-package #:generix-handbook)

(defun run-notes-mcp-tests ()
  "Replay the Notes MCP chapter under a disposable HOME after loading Generix."
  (let ((dir (uiop:ensure-directory-pathname
              (sb-posix:mkdtemp (namestring (merge-pathnames "notes-mcp-XXXXXX" (user-homedir-pathname)))))))
    (unwind-protect (generix-handbook.notes-mcp-test::check-all dir)
      (uiop:delete-directory-tree dir :validate t))))
