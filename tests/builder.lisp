;;;; Run from the Handbook root in a separate SBCL. Never dispatch a CLI request.
;;;; Only trusted literal arguments, invented files and in-memory selection records.
(require :asdf)
(let ((*compile-verbose* nil) (*load-verbose* nil)
      (dir (uiop:ensure-directory-pathname (or (uiop:getenvp "LILAC_OS_DIR") "../lilac-os/"))))
  (asdf:load-asd (truename (merge-pathnames "cl-lblm.asd" dir)))
  (asdf:load-system :cl-lblm))

(in-package #:cl-lblm)

(defun check-builder-lesson (directory)
  (let* ((page (uiop:read-file-string "pages/system/builder.md" :external-format :utf-8))
         (args '("desktop" "--plan" "--id" "gen-012"))
         (options (parse-build-cli-args args))
         (id (getf options :id))
         (book "handbook/edition/handbook.json"))
    (assert (search (format nil "lilac-build ~{~A~^ ~}" args) page))
    (assert (and (eq :desktop (getf options :mode)) (getf options :plan-only)
                 (equal "gen-012" id)))
    (assert (eq :error (getf (parse-build-cli-args
                              '("publish" "demo.tar.zst" "--push" "example" "--id" "gen-012" "--plan"))
                             :mode)))
    (labels ((path (relative)
               (sb-ext:native-namestring (merge-pathnames relative directory)))
             (put (relative text)
               (let ((file (merge-pathnames relative directory)))
                 (ensure-directories-exist file)
                 (with-open-file (out file :direction :output :if-exists :supersede)
                   (write-string text out))))
             (plan ()
               ;; Disable Git discovery inside a temporary subtree of the Handbook.
               ;; Explicit paths bypass home, host inventory and optional binary discovery.
               (let ((*build-search-paths* nil))
                 (plan-desktop-build (list :id id :generix-dir (path "generix")
                                           :lilac-os-dir (path "os") :cl-side2-dir (path "client")
                                           :generations-root (path "inventory")))))
             (report (plan)
               (with-output-to-string (out) (render-desktop-build-plan plan out)))
             (capture (plan name)
               ;; This path copies the common inputs, then substitutes a file for
               ;; the core. It never stages the compiler or executes that file.
               (let ((dest (path name)))
                 (%build-assemble-desktop-tree plan dest (path "placeholder"))
                 (%build-inputs dest))))
      (dolist (file '("generix/generix.asd" "generix/apps/a" "generix/lisp/b"
                      "generix/assets/c" "generix/scripts/d" "generix/build/libhal_wlroots.so"
                      "generix/build/libgenerix_side2_grid.so" "os/scripts/build-generix-core.lisp"
                      "client/cl-side2.asd" "placeholder"))
        (put file "fixture"))
      (let* ((original (plan)) (summary (report original))
             (bare (capture original "bare")))
        (assert (equal (getf original :shims) '("libhal_wlroots.so" "libgenerix_side2_grid.so")))
        (assert (search "Assemble self-contained generation tree (2 shims)" summary))
        (assert (not (assoc book (first bare) :test #'equal)))
        (put (concatenate 'string "generix/" book) "A")
        (put "generix/handbook/spare.txt" "left behind")
        (let* ((plan-a (plan)) (a (capture plan-a "first")))
          (put (concatenate 'string "generix/" book) "B")
          ;; Deliberately reuse the old plan. Assembly rereads the source directory.
          (let* ((plan-b (plan)) (b (capture plan-a "second")))
            (assert (and (equal original plan-a) (equal plan-a plan-b)
                         (equal summary (report plan-a)) (equal summary (report plan-b))))
            (assert (equal "A" (uiop:read-file-string (path (concatenate 'string "first/" book)))))
            (assert (equal "B" (uiop:read-file-string (path (concatenate 'string "second/" book)))))
            (assert (assoc "handbook/spare.txt" (first b) :test #'equal))
            (assert (and (equal (first a) (first b)) (not (equal (second a) (second b)))))
            (format t "~&~A  same plan  absent -> A -> B  spare.txt included~%" id))))))
  ;; Test the system slot decision alone. No extraction, ledger I/O or trial token.
  (let* ((options (parse-build-cli-args '("desktop" "--install" "--id" "gen-012")))
         (first (%world-published-state :desktop "gen-011" nil nil t nil)))
    (assert (and (getf options :install-p) (not (getf options :activate-p))
                 (getf options :trial-p) (not (getf options :set-known-good))))
    (dolist (prior (list nil first))
      (let* ((expected (if prior "gen-011" "gen-012"))
             (after (%world-published-state :desktop (getf options :id) prior
                                            (getf options :activate-p) (getf options :trial-p)
                                            (getf options :set-known-good))))
        (assert (and (equal (getf after :active) expected)
                     (equal (getf after :known-good) expected) (null (getf after :trial))))
        (format t "~&~A  active ~A  known good ~A  trial -~%"
                (if prior "existing" "empty") expected expected)))))

(ensure-directories-exist "build/")
(let ((directory (uiop:ensure-directory-pathname
                  (sb-posix:mkdtemp (namestring (merge-pathnames "build/builder-XXXXXX" (truename ".")))))))
  (unwind-protect (check-builder-lesson directory)
    (uiop:delete-directory-tree directory :validate t)))
(format t "~&[PASS] Desktop planning, staged inputs and two install decisions.~%")
