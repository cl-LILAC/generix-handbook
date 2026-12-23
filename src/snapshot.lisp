(in-package #:generix-handbook)

;; The only projects loaded into the registry process are Generix and its
;; Lisp client. Read the other trees as Git objects at the reviewed commits.
(defparameter *companion-revisions*
  '(:lilac-os "c5f787b881c169300b1dbdbde257ab4b0c7abfb1"
    :lilac-init "af98561cc56ff5f113f008540e6e9e007e4e7d63"
    :herbarium "84f2a11a0d24d23e603c7f03dbdd06584ca49042"
    :side2d "5a2eaf6ed7a6513112a5de650c6efc76fba96e27"
    :cadrlet "0fff2facac99a6a9c19b9b7801287e46236f08d6"
    :glish "6dad837cdf32c4cdf31387de5654387da28d6661"
    :glisp "c01d4e0ac90aca611aef4dbb8aae1f4206f28d00"
    :generix-font "21017a38765e1bda5b551de32589a9eb17b606c6"))

(defun projects ()
  (list* :generix :cl-side2
         (loop for (name) on *companion-revisions* by #'cddr collect name)))

(defun project-key (name)
  ;; Do not turn an arbitrary command-line argument or file prefix into
  ;; a pathname, environment variable or interned symbol.
  (find name (projects) :test #'equal :key #'string-downcase))

(defun project-root (key)
  (case key
    (:generix *generix*)
    (:cl-side2 *side2*)
    (:lilac-os *lilac-os*)
    (otherwise
     (unless (member key (projects)) (error "Unknown project ~S" key))
     (repo-dir (format nil "~A_DIR" (substitute #\_ #\- (symbol-name key)))
               (format nil "../~(~A~)/" key)))))

(defun commit-id-p (id)
  (and (stringp id) (= 40 (length id)) (every (lambda (c) (digit-char-p c 16)) id)))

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
  (list* :generix (revision *generix*) :cl-side2 (revision *side2*) *companion-revisions*))

(defun read-evidence (&optional (path (at-root "evidence.sexp")))
  (with-open-file (in path :external-format :utf-8)
    (with-standard-io-syntax
      (let* ((*read-eval* nil) (data (read in)))
        (unless (and (eql 1 (getf data :version)) (getf data :pages)
                     (getf (getf data :sources) :generix) (eq :eof (read in nil :eof)))
          (error "Invalid Handbook evidence file ~A" path))
        data))))

;; Indexing a pinned Git tree and executing the tests in a checkout are
;; different operations. A release needs them to describe the same code.
(defun checkout-revision (key)
  (let ((root (project-root key)))
    (and (ignore-errors (equal "" (git-output root "rev-parse" "--show-prefix")))
         (revision root))))

(defun check-roots (expected &key (read-revision #'checkout-revision) (stream *standard-output*))
  (let ((success t))
    (dolist (repo (projects) success)
      (let* ((wanted (getf expected repo)) (actual (funcall read-revision repo))
             (ok (and (commit-id-p wanted) (equal actual wanted))))
        (format stream "~&~A  ~(~A~)  ~A" (if ok "ok" "!!") repo (or actual "unavailable"))
        (unless ok
          (setf success nil)
          (format stream "  (expected ~A, clean  ~A_DIR)"
                  (if (commit-id-p wanted) wanted "a reviewed revision")
                  (substitute #\_ #\- (symbol-name repo))))
        (terpri stream)))))

(defun published-files (data repo sha)
  "In a minimal checkout, admit only paths previously checked at the very same commit."
  (when (equal sha (getf (getf data :sources) repo))
    (let ((prefix (format nil "~(~A~)/" repo)))
      (remove-duplicates
       (loop for (nil . rows) in (getf data :pages)
             append (loop for (path) in rows when (starts-with prefix path) collect path))
       :test #'equal))))

(defun project-files (key paths)
  (loop for file in (uiop:split-string paths :separator '(#\Nul))
        when (plusp (length file)) collect (format nil "~(~A~)/~A" key file)))

(defun source-files ()
  (let ((evidence (when (probe-file (at-root "evidence.sexp")) (read-evidence))))
    (append
     (loop for key in '(:generix :cl-side2) append
       (project-files key (git-output (project-root key) "ls-files" "-z")))
     (loop for (key sha) on *companion-revisions* by #'cddr
           for root = (project-root key)
           for files = (and (probe-file root)
                            (ignore-errors (git-output root "ls-tree" "-rz" "--name-only" sha)))
           append (if files (project-files key files) (published-files evidence key sha))))))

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

(defun command-line-records (&optional (path (at-root "command-lines.sexp")))
  "Use the reviewed dispatch index even in a two-checkout preview. The release
gate independently regenerates it from Git blobs for the pinned revisions."
  (with-open-file (in path :external-format :utf-8)
    (with-standard-io-syntax
      (let* ((*read-eval* nil) (data (read in)) (groups (getf data :groups)))
        (unless (and (eql 1 (getf data :version)) (eq :eof (read in nil :eof))
                     (equal (mapcar #'car groups) '(:glish :herbarium :lilac-init :lilac-os :side2d)))
          (error "Invalid command index. Run make refresh-commands."))
        (loop for (repo sha . rows) in groups append
          (progn
            (unless (equal sha (getf *companion-revisions* repo))
              (error "Command index for ~A is stale. Run make refresh-commands." repo))
            (loop for (kind name source line doc detail guide) in rows
                  collect (list :kind kind :name name :label name :doc doc
                                :source source :source-line line :detail detail :guide guide))))))))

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
      (asdf:load-system "generix/merge-train" :verbose nil)
      (load (at-root "src/extract.lisp")))
    (let* ((records (funcall (symbol-function 'extract-records) (truename *generix*)))
           (snapshot (list :version 1 :sources before :records (append records (command-line-records))
                           :files (source-files))))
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
              (length (getf snapshot :records)) (length (getf snapshot :files)))
      snapshot)))
