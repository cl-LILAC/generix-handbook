;;;; Use the example as code and the page strictly as data. Require the table
;;;; seen in every reader to agree with the provider's requests byte for byte.
(require :asdf)
(let* ((page (uiop:read-file-string "pages/system/login.md" :external-format :utf-8))
       (trace (with-output-to-string (*standard-output*)
                (load "examples/login-trace.lisp" :verbose nil :print nil))))
  (assert (search (format nil "~%```text~%~A```~%" trace) page))
  (write-string trace)
  (format t "~&[PASS] Every launch in the lesson matches the desktop session provider.~%"))
