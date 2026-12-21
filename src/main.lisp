;;;; SBCL script entry point. The fast path does not load desktop packages.
(require :asdf)
(load (merge-pathnames "package.lisp" *load-truename*))
(in-package #:generix-handbook)
(dolist (file '("parser" "snapshot" "resolver" "book" "catalog" "drift" "export"))
  (load (at-root (format nil "src/~a.lisp" file))))

(defun help ()
  (format t "Usage: lilac-handbook COMMAND~%~%
  lint [PATH ...]       Lint local pages or - for stdin, no desktop required
  snapshot              Refresh the registry from Generix and cl-side2
  check [VOLUME]        Check page references in a fresh Generix image
  show ID|UTILITY [--reader user|hacker|designer]
  which UTILITY | FILE[:LINE] | SYMBOL | KIND:NAME
  drift [REV]           Compare the published edition to a Generix commit without loading it
  drift-os [REV]        Compare against a lilac-os commit
  drift-repo REPO [REV] Compare against a specific project, e.g. side2d
  drift-all             Compare all cited projects to local HEADs
  verify-roots [--published]
                        Check clean source trees for a new or published edition
  search QUERY          Find a manual, then related passages (alias for lookup)
  lookup QUERY          Find text, page IDs and references
  mcp [--edition PATH]  Serve offline manuals on stdio (make mcp)
  catalog [KIND [TEXT]] List chapter coverage or search a stock registry
                        app mode cmd setting tour mcp protocol presentation cli glish
  catalog sym TEXT      Search the local Lisp definition index
  preview [VOLUME]      Build build/index.html and GitHub editions
  export [VOLUME]       Write build/handbook.json for the preview reader
  test                  Run standalone tests, no desktop required
  integration [VOLUME]  Verify registry, chapters, examples and available emulator

VOLUME defaults to all volumes. Choose one of ~{~A~^, ~}.~%"
          (mapcar (lambda (volume) (getf volume :id)) *volumes*)))

(defun read-page (file)
  (let* ((stdin (equal "-" file))
         (text (if stdin (uiop:slurp-stream-string *standard-input*)
                   (uiop:read-file-string file :external-format :utf-8)))
         (page (parse-page text)))
    (list* :path (if stdin "<stdin>" (namestring file))
           :raw-lines (cons "" (uiop:split-string text :separator '(#\Newline)))
           page)))

(defun report-pages (pages index stale)
  (let ((errors 0) (warnings 0) (refs 0))
    (dolist (page pages)
      (incf refs (length (getf page :refs)))
      (dolist (d (page-issues page index :stale stale))
        (if (eq (getf d :severity) :error) (incf errors) (incf warnings))
        (format *error-output* "~a:~d:~d: ~(~a~) ~a ~a~%" (getf page :path)
                (getf d :line) (getf d :column) (getf d :severity)
                (getf d :code) (getf d :message))))
    (format *error-output* "~d page~:p, ~d inline reference~:p, ~d error~:p, ~d warning~:p~%"
            (length pages) refs errors warnings)
    (zerop errors)))

(defun read-volume (volume)
  (let* ((pattern (getf volume :files))
         (pages (loop for path in (directory (at-root pattern))
                      collect (list* :volume (getf volume :id) (read-page path)))))
    (unless pages (error "No Handbook pages found for ~a" pattern))
    (stable-sort pages #'< :key
                 (lambda (p) (or (ignore-errors (parse-integer (field p "order"))) 0)))))

(defun page-list (args &optional volume)
  ;; Preserve explicit lint order, including stdin.
  (cond (args (mapcar #'read-page args))
        (volume (read-volume volume))
        (t (mapcan #'read-volume *volumes*))))

(defun targeted-lint-index (pages snapshot)
  "Resolve links against the rest of the book, reporting only requested pages.
An editor buffer (stdin or a standalone draft) replaces its on-disk ID.
Keep duplicate IDs among the requested inputs visible to PAGE-ISSUES."
  (let* ((index (make-index pages snapshot))
         (table (index-pages index)))
    ;; Standalone lint also works in a partial checkout with missing volumes.
    (dolist (volume *volumes*)
      (dolist (path (directory (at-root (getf volume :files))))
        (let* ((page (read-page path))
               (id (page-id page)))
          (when (and (stringp id) (not (gethash id table)))
            (setf (gethash id table) (list (list* :volume (getf volume :id) page)))))))
    index))

(defun run-tests (tests)
  (dolist (test tests)
    (load (at-root (format nil "tests/~(~A~).lisp" test)))
    (uiop:symbol-call :generix-handbook (format nil "RUN-~A-TESTS" test))))

(defun run-studio-tests ()
  ;; Only reviewed programs are loaded. Listings in the book are compared
  ;; with known text before the evaluator or the editor sees that text.
  (load (at-root "tests/chroma.lisp"))
  (uiop:symbol-call :generix.handbook-chroma-tests :run-palette-test
                    (at-root "pages/studio-palette.md"))
  (let ((emulator (uiop:symbol-call :generix.gbc-studio :sameboy-available-p)))
    (unless emulator
      (when (or (uiop:getenvp "HANDBOOK_CAPTURE") (uiop:getenvp "REQUIRE_SAMEBOY"))
        (error "Build the SameBoy shim and boot ROMs before running the emulator checks."))
      (format t "~&SameBoy unavailable. Skipping live frame, debugger, window and ruby checks.~%"))
    (run-tests (append '(keys language editor live extension)
                       (and emulator '(runtime window ruby))))))

(defun run-chapter-tests (pages)
  (dolist (volume *volumes*)
    (when (volume-pages volume pages)
      (if (equal (getf volume :id) "chroma")
          (run-studio-tests)
          (run-tests (getf volume :tests))))))

(defun parse-depth (args)
  (cond ((null args) :user)
        ((and (= 2 (length args)) (equal (first args) "--reader"))
         (find (second args) '(:user :hacker :designer) :test #'string-equal))))

(defun main (args)
  (let* ((cmd (first args)) (rest (rest args))
         (full (member cmd '("snapshot" "check" "integration" "preview" "export") :test #'equal))
         (volume (and full (not (equal cmd "snapshot")) (= 1 (length rest))
                      (volume-by-id (first rest)))))
    (cond ((or (not cmd) (member cmd '("-h" "--help" "help") :test #'equal))
           (help) (return-from main 0))
          ((not (or (and full (or (null rest) volume))
                    (and (equal cmd "test") (null rest))
                    (and (member cmd '("drift" "drift-os") :test #'equal) (<= (length rest) 1))
                    (and (equal cmd "drift-repo") (<= 1 (length rest) 2) (project-key (first rest)))
                    (and (equal cmd "drift-all") (null rest))
                    (and (equal cmd "verify-roots") (or (null rest) (equal rest '("--published"))))
                    (equal cmd "lint")
                    (and (equal cmd "catalog")
                         (or (null rest)
                             (and (<= (length rest) 2)
                                  (assoc (first rest) *catalog-kinds* :test #'equal))
                             (and (= 2 (length rest)) (equal "sym" (first rest))
                                  (plusp (length (second rest))))))
                    (and (member cmd '("lookup" "search" "which") :test #'equal) (= 1 (length rest)))
                    (and (equal cmd "show") rest (parse-depth (cdr rest)))))
           (help) (return-from main 2))
          ((equal cmd "verify-roots")
           (let ((expected (if rest (getf (read-evidence) :sources) (sources))))
             (return-from main (if (check-roots expected) 0 1))))
          ((equal cmd "drift-repo")
           (report-drift (second rest) :repo (project-key (first rest)))
           (return-from main 0))
          ((equal cmd "drift-all")
           (let ((missing nil))
             (dolist (repo (projects))
               (handler-case (report-drift nil :repo repo)
                 (error (e)
                   (format *error-output* "~&~(~a~) unavailable. ~a~%" repo e)
                   (push repo missing))))
             (return-from main (if missing 1 0))))
          ((member cmd '("drift" "drift-os") :test #'equal)
           (report-drift (first rest) :repo (if (equal cmd "drift") :generix :lilac-os))
           (return-from main 0))
          ((equal cmd "test")
           (run-tests '(parser resolver drift catalog))
           (format t "Standalone parser, resolver, renderer, catalog and drift checks passed.~%")
           (return-from main 0)))
    (let* ((snapshot
             (handler-case
                 (cond (full (refresh-snapshot :test (equal cmd "integration") :volume (getf volume :id)))
                       (t (load-snapshot)))
               (error (c)
                 (format *error-output* "Registry unavailable. ~a~%" c)
                 (return-from main 3))))
           (stale (and snapshot (not full) (stale-p snapshot))))
      (when (equal cmd "snapshot") (return-from main 0))
      (when stale
        (format *error-output* "Warning: snapshot may be stale. Run lilac-handbook snapshot.~%"))
      (let* ((targets (and (equal cmd "lint") rest))
             (all (page-list targets))
             (pages (if volume (volume-pages volume all) all))
             (index (if targets (targeted-lint-index pages snapshot) (make-index all snapshot))))
        (cond
          ((equal cmd "catalog") (catalog-report pages index snapshot rest))
          ((member cmd '("lookup" "search" "which") :test #'equal)
           (let* ((query (page-trim (first rest)))
                  (manual (source-manual pages query index snapshot))
                  (pinned (and (equal cmd "which") (source-query query)
                               (not snapshot) (probe-file (at-root "evidence.sexp"))
                               (getf (read-evidence) :pages)))
                  (matches (if (equal cmd "which") (which-pages pages query index pinned)
                               (remove-if-not
                                (lambda (page)
                                  (some (lambda (line) (search query line :test #'char-equal))
                                        (getf page :raw-lines)))
                                pages))))
             (when manual (setf matches (cons manual (remove manual matches))))
             (when pinned (format *error-output* "Using published source ranges from evidence.sexp.~%"))
             (dolist (page matches)
               (format t "~a  ~a  [~a]~%" (page-id page) (field page "title") (field page "status")))
             (if matches 0 1)))
          ((equal cmd "show")
           (let ((page (source-manual pages (first rest) index snapshot)))
             (unless page (format *error-output* "Unknown page ~a~%" (first rest)) (return-from main 1))
             (unless snapshot
               (format *error-output* "No snapshot. Showing original references.~%"))
             (write-string (render-text page index (parse-depth (cdr rest)))) 0))
          (t
           (unless snapshot
             (format *error-output* "Syntax lint only. Run lilac-handbook check to verify registry references.~%"))
           (unless (report-pages pages index stale) (return-from main 1))
           (when (equal cmd "integration")
             (run-chapter-tests pages))
           (when (member cmd '("export" "preview") :test #'equal)
             (write-preview pages index snapshot :html (equal cmd "preview")))
           0))))))

(uiop:quit (handler-case (main (uiop:command-line-arguments))
             (error (condition)
               (format *error-output* "lilac-handbook: ~a~%" condition) 2)))
