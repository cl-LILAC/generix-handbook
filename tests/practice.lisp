;;;; Run only in the practice child of tests/workspace.lisp.
(in-package #:cl-user)

(assert (not generix.side2-ui:*side2-auto-connect*))
(let ((source generix.switchyard-app:*switchyard-source*))
  (assert (eq source #'practice-switchyard-source))
  (loop for (topic) in generix.switchyard-app::*feeds*
        for result = (generix.switchyard-app::fetch-topic topic source)
        do (assert (and (null (second result))
                        (search "offline" (third result))))))
(let ((provider generix.workbench:*switchyard-notes-provider*)
      (pages (generix.workbench::scan-pages)))
  ;; Check the identity before exercising the failure path.
  (assert (eq provider #'practice-note-provider))
  (assert (null (funcall provider :list)))
  (assert (eq :error (first (generix.workbench::request-note-data provider :publish nil))))
  (assert (equal '("Index" "Lab/Run") (sort (mapcar #'generix.workbench:page-id pages) #'string<)))
  (flet ((note (name)
           (uiop:read-file-string (merge-pathnames name generix.workbench:*notes-dir*))))
    (assert (search "[[Lab/Run#checks|Run the checks]]" (note "Index.md")))
    (assert (search "- [ ] Check the input file" (note "Lab/Run.md")))))

;; These are the two Listener expressions in the agent tools chapter.
(let ((prefix (namestring (merge-pathnames "run/generix/" (user-homedir-pathname)))))
  (assert (equal (concatenate 'string prefix "generix-mcp.sock")
                 (and (generix.workbench:workbench-mcp-running-p)
                      (generix.workbench:workbench-mcp-socket-path))))
  (assert (equal (concatenate 'string prefix "generix-mcp.sock")
                 (and (generix.agent-bus:agent-bus-running-p)
                      (generix.agent-bus:agent-bus-socket-path)))))
(format t "~&[PASS] Practice notebook, blocked publication and private unified MCP socket.~%")
