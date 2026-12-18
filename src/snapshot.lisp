(in-package #:generix-handbook)

;; World crosses a repository boundary. Reference these public files at a
;; fixed revision, without loading a host daemon or requiring a third checkout
;; for a preview. The release test verifies the paths with git cat-file.
(defparameter *os-revision* "04f60bedc3e0a605d3c4e4b399b5fb74b8a3169b")
(defparameter *os-files*
  '("lilac-os/lisp/world-client.lisp" "lilac-os/lisp/world-commands.lisp"
    "lilac-os/lisp/hostd.lisp" "lilac-os/lisp/world-storage.lisp"
    "lilac-os/lisp/build.lisp" "lilac-os/scripts/build-generix-core.lisp"
    "lilac-os/docs/save-world.md"))

;; One private, derived cache per checkout. Never put printed Lisp objects,
;; absolute paths, or the runtime setting values into web output.
(defun git-output (root &rest args)
  (string-right-trim '(#\Return #\Newline)
                     (uiop:run-program (list* "git" "-C" (namestring root) args)
                                       :output :string :error-output :string)))

(defun revision (root)
  (when (probe-file root)
    (ignore-errors
      (let ((sha (git-output root "rev-parse" "--verify" "HEAD")))
        ;; The book also cites build files and launchers with no extension.
        ;; Let Git exclude ignored artifacts, never filter evidence by suffix.
        (if (zerop (length (git-output root "status" "--porcelain" "--untracked-files=normal")))
            sha (concatenate 'string sha "+dirty"))))))

(defun sources ()
  (list :generix (revision *generix*) :cl-side2 (revision *side2*) :lilac-os *os-revision*))

(defun stale-p (snapshot)
  ;; Two different edits can both look like HEAD+dirty. Warn for either one.
  (let ((now (sources)))
    (or (not (equal now (getf snapshot :sources)))
        (loop for (name sha) on now by #'cddr
              thereis (or (null sha) (search "+dirty" sha))))))

(defun load-snapshot (&optional (path *cache*))
  "Read a local snapshot. The Lisp reader cannot evaluate forms in it."
  (with-open-file (in path :if-does-not-exist nil :external-format :utf-8)
    (when in
      (with-standard-io-syntax
        (let* ((*read-eval* nil) (snapshot (read in)))
          (unless (and (eql 1 (getf snapshot :version)) (getf snapshot :records)
                       (eq :eof (read in nil :eof)))
            (error "Invalid registry cache. Run lilac-handbook snapshot."))
          snapshot)))))

(defun refresh-snapshot (&key test volume)
  (let* ((asd (merge-pathnames "generix.asd" *generix*))
         (before (sources)))
    (unless (and (probe-file asd)
                 (probe-file (merge-pathnames "cl-side2.asd" *side2*)))
      (error "Set GENERIX_DIR and CL_SIDE2_DIR to the two source checkouts."))
    (format *error-output* "Reading registries from ~a~%" asd)
    (let ((*standard-output* *error-output*)
          (*compile-verbose* nil)
          (*load-verbose* nil))
      (asdf:load-asd (truename (merge-pathnames "cl-side2.asd" *side2*)))
      (asdf:load-asd (truename asd))
      (asdf:load-system :generix :verbose nil)
      (load (at-root "src/extract.lisp")))
    (let* ((records (funcall (symbol-function 'extract-records) (truename *generix*)))
           (files (uiop:split-string (git-output *generix* "ls-files" "-z")
                                     :separator '(#\Nul)))
           (snapshot (list :version 1 :sources before :records records
                           :files (append *os-files*
                                          (loop for f in files when (plusp (length f))
                                                collect (concatenate 'string "generix/" f))))))
      (unless (equal before (sources))
        (error "Source versions changed during extraction. Retry with a consistent checkout."))
      (when test
        (load (at-root "tests/extract.lisp"))
        (funcall (symbol-function 'run-extract-tests) records volume))
      (write-atomically *cache*
        (lambda (out)
          (with-standard-io-syntax
            (let ((*print-pretty* nil)) (write snapshot :stream out)))))
      (format *error-output* "~d registry records, ~d files. Snapshot saved.~%"
              (length records) (length (getf snapshot :files)))
      snapshot)))
