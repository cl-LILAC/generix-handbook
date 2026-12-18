;;;; Run from the Handbook root after building glish and glisp/egl.
;;;; Trusted fixtures only. Never load or execute a command from Markdown.
(require :asdf)
(defvar *companion-glisp* (uiop:ensure-directory-pathname
                         (or (uiop:getenvp "GLISP_DIR") "../glisp/")))
(defvar *companion-glish* (truename (or (uiop:getenvp "GENERIX_GLISH_BIN")
                                        "../glish/build/glish")))
(let* ((page (uiop:read-file-string "pages/workbench/glish.md" :external-format :utf-8))
       (examples '(
          (",(+ 20 22)" "42")
          ("/usr/bin/printf '[%s]\\n' ,(list \"Desk lamp\" \"Fan\")" "[(Desk lamp Fan)]")
          ("/usr/bin/printf '[%s]\\n' ,@(list \"Desk lamp\" \"Fan\")" "[Desk lamp]~%[Fan]")
          (",(list 20 22) | ,(reduce #'+ *pipe-input*)" "42")
          (",(list 20 22) | /usr/bin/cat | ,(mapcar #'stringp (lines))" "T~%T")
          (",(list 20 22) | /usr/bin/cat | ,(reduce #'+ (mapcar #'parse-integer (lines)))" "42")
          (",(list (cons \"Desk lamp\" 20) (cons \"Fan\" 22)) | ,(mapcar #'cdr *pipe-input*) | ,(reduce #'+ *pipe-input*)" "42")
          (",(package-name *package*)" "GLISH-USER"))))
  (dolist (example examples)
    (destructuring-bind (command expected) example
      (assert (search (format nil "~%~A~%" command) page))
      (let ((response (uiop:run-program (list (namestring *companion-glish*) "-c" command)
                                        :output :string :error-output :interactive :input nil)))
        (assert (equal (format nil (concatenate 'string expected "~%")) response)))))
  (format t "~&[PASS] ~D literal glish exercises against a fresh process per command.~%" (length examples)))

;; Compare command description and execution in one shell, separate from the
;; reader's session. If glish unifies the lookup rules, update this lesson.
(let* ((page (uiop:read-file-string "pages/agents/command-lines.md" :external-format :utf-8))
       (command "echo() { printf SHADOW; }; type echo; echo Hello"))
  (assert (search (format nil "glish -c '~A'" command) page))
  (assert (equal (format nil "echo is a shell function~%Hello~%")
                 (uiop:run-program (list (namestring *companion-glish*) "-c" command)
                                   :output :string :error-output :interactive :input nil)))
  (format t "~&[PASS] glish type describes a function while the builtin runs.~%"))

(let ((*compile-verbose* nil) (*load-verbose* nil))
  (asdf:load-asd (truename (merge-pathnames "glisp.asd" *companion-glisp*)))
  (asdf:load-system "glisp/egl"))
(let* ((glisp:*shaders* (make-hash-table :test #'eq))
       (p (glisp:compile-shader-from-string "(vec4 (.x uv) 0.25 (- 1.0 (.x uv)) 1.0)" :name :strip))
       (expected #(64 64 191 255 191 64 64 255)))
  (assert (equalp '((0.25 0.25 0.75 1) (0.75 0.25 0.25 1))
                  (loop for x in '(0.25 0.75)
                        collect (multiple-value-list (glisp:shader-eval-cpu p x 0.5 2 1)))))
  (unwind-protect
       (multiple-value-bind (pixels err) (glisp.egl:egl-render-shader-to-octets p 2 1)
         (when err (error "~A" err))
         (assert (= 8 (length pixels)))
         (assert (every (lambda (a b) (<= (abs (- a b)) 1)) pixels expected))
         (format t "~&[PASS] glisp CPU and GLES agree at the two pixel centres. RGBA ~S on ~A.~%"
                 pixels (glisp.egl:egl-renderer-info)))
    (glisp.egl:egl-shutdown)))
