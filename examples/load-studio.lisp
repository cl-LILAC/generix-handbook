;;;; Load the debugger from the same checkouts as the Handbook CLI.
(require :asdf)
(let ((base (uiop:pathname-parent-directory-pathname
             (uiop:pathname-directory-pathname *load-truename*)))
      (*compile-verbose* nil) (*load-verbose* nil))
  (flet ((system (key directory name)
           (asdf:load-asd
            (truename (merge-pathnames name (uiop:ensure-directory-pathname
                                             (or (uiop:getenvp key)
                                                 (merge-pathnames directory base))))))))
    (system "CL_SIDE2_DIR" "../cl-side2/" "cl-side2.asd")
    (system "GENERIX_DIR" "../generix/" "generix.asd"))
  (asdf:load-system "generix/gbc-studio" :verbose nil))
