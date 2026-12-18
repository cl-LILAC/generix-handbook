(in-package #:generix-handbook)

(defpackage #:generix-handbook.bench-routes
  (:use #:cl)
  (:local-nicknames (#:wb #:generix.workbench) (#:ed #:generix.editor)))

(in-package #:generix-handbook.bench-routes)

(defun example (page language text)
  ;; Only exercise trusted test literals, never instructions read from the book.
  (let ((file (generix-handbook::at-root (format nil "pages/workbench/~A.md" page))))
    (assert (search (format nil "~%```~A~%~A~%```~%" language text)
                    (uiop:read-file-string file :external-format :utf-8))))
  text)

(defun check-pins (dir)
  (let ((wb:*workbench-pins-path* (merge-pathnames "pins.sexp" dir))
        (wb::*workbench-pins* nil)
        (wb::*workbench-pins-loaded-path* :unloaded)
        (wb::*live-workbenches* (make-hash-table))
        (generix.settings:*auto-save-config-p* nil)
        (generix.sound:*sound-player-command* nil)
        (generix.session:*active-session* nil))
    (flet ((args (text) (generix.json:parse-json (example "workbench-tools" "json" text)))
           (pins () (gethash "pins" (wb::%tool-wb-list-pins nil nil))))
      (assert (zerop (length (pins))))
      (let* ((request (args "{\"action\":\"pin\",\"kind\":\"reference\",\"target\":\"GENERIX.WORKBENCH:OPEN-WORKBENCH-DOCS\",\"label\":\"Docs lookup\"}"))
             (pin (gethash "pin" (wb::%tool-wb-pin-item nil request))))
        (assert (eq 'wb:open-workbench-docs (wb::%resolve-symbol-spec (gethash "target" pin))))
        (setf (gethash "label" request) "Changed")
        (wb::%tool-wb-pin-item nil request)
        (wb::%load-pins-from-disk t)
        (assert (= 1 (length (pins))))
        (assert (equal "Docs lookup" (gethash "label" (aref (pins) 0)))))
      (let ((undo (args "{\"action\":\"unpin\",\"kind\":\"reference\",\"target\":\"GENERIX.WORKBENCH:OPEN-WORKBENCH-DOCS\"}")))
        (assert (eq t (gethash "removed" (wb::%tool-wb-pin-item nil undo))))
        (let ((again (wb::%tool-wb-pin-item nil undo)))
          (assert (and (eq t (gethash "ok" again)) (eq :false (gethash "removed" again)))))
        (wb::%load-pins-from-disk t)
        (assert (zerop (length (pins))))))))

(defun check-routing ()
  (let* ((text (example "editor" "lisp" "(cl:mapcar #'cl:1+ '(2 3))"))
         (buffer (ed:make-editor-buffer :text text)))
    (setf (ed:buffer-cursor-col buffer) 6)
    (assert (eq 'cl:mapcar (wb::%marg-symbol-at-cursor buffer)))
    (assert (equal "FUNCTION" (wb::%marg-symbol-kind 'cl:mapcar))))
  ;; Resolve modes without entering any of them or starting a process.
  (let ((args (generix.json:parse-json (example "workbench" "json" "{\"mode\":\"docs\"}"))))
    (assert (eq :docs (wb::%wb-parse-mode nil (gethash "mode" args)))))
  (assert (eq :repl (wb::%wb-parse-mode nil "shell")))
  (assert (eq :lisp-shell (wb::%wb-parse-mode nil "terminal"))))

(in-package #:generix-handbook)

(defun run-bench-routes-tests ()
  "Check the Margin example, mode routing and private reference pin store."
  (generix-handbook.bench-routes::check-routing)
  (let ((dir (uiop:ensure-directory-pathname
              (sb-posix:mkdtemp (namestring (at-root "build/bench-routes-XXXXXX"))))))
    (unwind-protect (generix-handbook.bench-routes::check-pins dir)
      (uiop:delete-directory-tree dir :validate t)))
  (format t "~&Workbench Margin, mode aliases and reference pin round trip checked.~%")
  t)
