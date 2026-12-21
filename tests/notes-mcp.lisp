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
  (dispatch (generix.json:encode-json
             (wb::%wb-jobj "jsonrpc" "2.0" "id" 10 "method" "tools/call"
                           "params" (wb::%wb-jobj "name" name
                                                  "arguments" (apply #'wb::%wb-jobj args))))))

(defun payload (reply)
  (let ((result (gethash "result" reply)))
    (assert (eq :false (gethash "isError" result)))
    (gethash "structuredContent" result)))

(defun check-all (dir)
  (let* ((generix.session:*active-session* nil)
         (wb::*workbench-mcp-server* nil)
         (wb::*live-workbenches* (make-hash-table))
         (wb:*notes-dir* dir)
         (wb:*workbench-pins-path* (merge-pathnames "pins.sexp" dir))
         (wb:*workbench-state-path* (merge-pathnames "state.sexp" dir))
         (app (make-instance 'wb:workbench-app))
         (wb::*mcp-workbench-app* app)
         (notes (make-instance 'wb::notes-state))
         (buf (generix.editor:make-editor-buffer :name "Lamp" :text "Count 2")))
    (setf (gethash app wb::*live-workbenches*) t
          (wb::notes-model app) notes
          (gethash buf (wb::note-buffers notes))
          (wb:make-page :kind :switchyard :id "remote-1" :title "Lamp"))
    (push buf (wb::documents app))
    (let ((listing (payload (example "{\"jsonrpc\":\"2.0\",\"id\":1,\"method\":\"tools/call\",\"params\":{\"name\":\"wb_buffers\",\"arguments\":{\"action\":\"list\"}}}"))))
      (assert (some (lambda (row) (and (equal "Lamp" (gethash "name" row))
                                      (eq t (gethash "remote_note" row))))
                    (gethash "buffers" listing))))
    (dolist (args '(("action" "edit" "text" "Changed") ("action" "save" "force" t)))
      (let ((reply (apply #'call-tool "wb_buffers" "name" "Lamp" args)))
        (assert (eql -32602 (gethash "code" (gethash "error" reply))))))
    (assert (equal "Count 2" (gethash "text" (payload (call-tool "wb_buffers" "name" "Lamp" "action" "read")))))))

(in-package #:generix-handbook)

(defun run-notes-mcp-tests ()
  "Replay the Notes MCP chapter under a disposable HOME after loading Generix."
  (let ((dir (uiop:ensure-directory-pathname
              (sb-posix:mkdtemp (namestring (merge-pathnames "notes-mcp-XXXXXX" (user-homedir-pathname)))))))
    (unwind-protect (generix-handbook.notes-mcp-test::check-all dir)
      (uiop:delete-directory-tree dir :validate t))))
