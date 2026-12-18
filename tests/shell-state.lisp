;;;; From the Handbook root, run sbcl --no-sysinit --no-userinit --script tests/shell-state.lisp.
;;;; Exercise only literal, reviewed commands. Never evaluate text from the chapter.
(require :asdf)

(let* ((binary (namestring (truename (or (uiop:getenvp "GENERIX_GLISH_BIN")
                                         "../glish/build/glish"))))
       (page (uiop:read-file-string "pages/workbench/shell-state.md" :external-format :utf-8))
       (probe "/usr/bin/printenv HB_LAMP || echo absent")
       (shade ",(get 'hb-lamp :shade \"empty\")")
       (trial (list probe shade "cd /usr" "export HB_LAMP=amber"
                    "(cd / && pwd && export HB_LAMP=blue && /usr/bin/printenv HB_LAMP && ,(setf (get 'hb-lamp :shade) \"blue\"))"
                    "/usr/bin/printenv HB_LAMP" shade "pwd" "/usr/bin/pwd"))
       (cleanup (list ",(progn (remprop 'hb-lamp :shade) (get 'hb-lamp :shade \"empty\"))"
                      "unset HB_LAMP" "cd -" probe)))
  (dolist (command (append trial cleanup))
    (assert (search (format nil "```glish~%~A~%```" command) page)))
  (let ((home (uiop:run-program '("/usr/bin/mktemp" "-d" "/tmp/handbook-shell.XXXXXXXX")
                                :output :line :input nil)))
    (unwind-protect
         (flet ((check (directory commands expected)
                  (let ((actual (uiop:run-program
                                 (list "/usr/bin/env" "-i" (concatenate 'string "HOME=" home)
                                       "PATH=/usr/bin:/bin" "/usr/bin/timeout" "10" binary
                                       "-c" (format nil "~{~A~^~%~}" commands))
                                 :directory directory :output :lines :input nil
                                 :error-output :interactive)))
                    (assert (equal expected actual) () "Expected ~S, got ~S." expected actual))))
           ;; A single process must keep the Lisp property while restoring both directories.
           (check #p"/" (append trial cleanup)
                  '("absent" "empty" "/" "blue" "blue" "amber" "blue" "/usr" "/usr"
                    "empty" "/" "absent"))
           ;; Supply the same directory explicitly. This checks process isolation,
           ;; not the interactive OSC 7 report or the Workbench tab controls.
           (check #p"/usr/" (list "pwd" probe shade) '("/usr" "absent" "empty")))
      (uiop:delete-empty-directory (uiop:ensure-directory-pathname home)))))
(format t "~&[PASS] glish subshell, child environment, Lisp property, cleanup and fresh process.~%")
