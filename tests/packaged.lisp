;;;; Exercise the relocated executable in worker mode without a live login.
;;;; This test reads an existing, trusted LILAC OS build. It never installs a generation.
(require :asdf)
(load (merge-pathnames "tests/test-dumped-worker.lisp"
                       (uiop:ensure-directory-pathname (or (uiop:getenvp "GENERIX_DIR") "../generix/"))))
(in-package #:generix.worker)

(dolist (name '("GENERIX_HANDBOOK_DIR" "HANDBOOK_DIR" "LILAC_GENERATION_DIR"))
  (sb-posix:unsetenv name))

(let* ((os (uiop:ensure-directory-pathname (or (uiop:getenvp "LILAC_OS_DIR") "../lilac-os/")))
       (edition (truename (uiop:ensure-directory-pathname (or (uiop:getenvp "EDITION") "examples/"))))
       (evidence (if (equal edition (truename "examples/")) #p"evidence.sexp"
                     (merge-pathnames "evidence.sexp" edition)))
       (root (truename (merge-pathnames "build/gen-001/" os)))
       (exe (merge-pathnames "generix-desktop" root))
       (answer
         (evaluate-in-image
          exe
          (format nil
             "(let* ((path (generix.handbook:handbook-path))
                     (book (generix.handbook::read-edition path))
                     (pages (generix.handbook::edition-pages book)))
                (assert (equal path (truename (merge-pathnames \"handbook/edition/handbook.json\" ~S))))
                (assert (generix.world:packaged-p))
                (assert (generix.protocol:find-command 'generix.handbook:open-handbook))
                (assert (generix.handbook::split-destination book \"first-steps#handbook\"))
                (assert (generix.handbook::split-destination book \"bindings#lookup\"))
                (assert (generix.handbook::find-page book \"studio-anatomy\"))
                (assert (generix.handbook::find-page book \"login\"))
                (assert (generix.handbook::split-destination book \"rescue#host\"))
                (assert (generix.handbook::split-destination book \"builder#stage\"))
                (assert (generix.handbook::split-destination book \"jobs#count\"))
                (assert (generix.handbook::catalog-lookup book \"cli:side2d tui\"))
                (assert (generix.handbook::catalog-lookup book \"cli:lilac-build desktop\"))
                (assert (generix.handbook::catalog-lookup book \"cli:side2d ctl fleet\"))
                (assert (generix.handbook::catalog-lookup book \"glish:type\"))
                (assert (= 7 (length (generix.handbook::edition-volumes book))))
                ;; The published edition and the next preview can have different guides.
                ;; Compare every route with the byte-verified packaged JSON.
                (let* ((data (generix.json:parse-json (uiop:read-file-string path :external-format :utf-8)))
                       (routes (generix.handbook::edition-routes book)))
                  (assert (plusp (length routes)))
                  (assert (equalp routes (generix.json:json-field data \"routes\"))))
                (assert (loop for page across pages always
                        (loop for group across (generix.json:json-field page \"figures\") always
                           (loop for fig across (generix.json:json-field group \"images\") always
                             (generix.handbook::load-illustration book fig)))))
                (length pages))" root))))
  (let* ((*read-eval* nil)
         (chapters (length (getf (uiop:read-file-form evidence) :pages))))
    (assert (and (plusp chapters) (equal (write-to-string chapters) answer)) () "~S" answer))
  (format t "PASS relocated desktop loads all ~A chapters and decodes every figure in its own generation.~%" answer))
