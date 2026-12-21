(in-package #:generix-handbook)

(defstruct (index (:constructor %make-index))
  (records (make-hash-table :test #'equalp))
  (files (make-hash-table :test #'equal))
  (pages (make-hash-table :test #'equal))
  (bound-keys nil)
  (snapshot-p nil))

(defun make-index (pages &optional snapshot)
  "Index pages and optionally a registry. Preserve ambiguity across packages."
  (let ((index (%make-index :snapshot-p (not (null snapshot)))))
    (dolist (page pages)
      (push page (gethash (page-id page) (index-pages index))))
    (dolist (file (getf snapshot :files))
      (setf (gethash file (index-files index)) t))
    (dolist (record (getf snapshot :records))
      (let ((kind (getf record :kind)) (name (getf record :name))
            (owner (getf record :owner)))
        (when (and (equal "key" kind) (getf record :chords))
          (push (list :kind kind :target name) (index-bound-keys index)))
        (push record (gethash (cons kind name) (index-records index)))
        (when owner
          (let ((qualified (format nil "~a~a~a" owner (if (equal kind "mcp") "/" ":") name)))
            (push record (gethash (cons kind qualified) (index-records index)))))))
    index))

(defun file-cover-p (pattern path)
  ;; Only a terminal /** means a directory. Author text is never a shell glob.
  (if (uiop:string-suffix-p pattern "/**")
      (starts-with (subseq pattern 0 (- (length pattern) 2)) path)
      (equal pattern path)))

(defun page-has-anchor-p (page anchor)
  (some (lambda (r) (and (equal "anchor" (getf r :kind))
                         (equal anchor (getf r :target))))
        (getf page :refs)))

(defun resolve-reference (index kind target &key cover)
  "Return a typed record or NIL and a reason. Never intern names from Markdown."
  (labels ((missing () (values nil (format nil "Unknown ~a ~s" kind target))))
    (cond
      ((equal kind "anchor") (list :label "" :anchor target))
      ((equal kind "link")
       (multiple-value-bind (id anchor) (split-first #\# target)
         (let ((page (first (gethash id (index-pages index)))))
           (if (and page (or (null anchor) (page-has-anchor-p page anchor)))
               (list :label (field page "label") :page id :anchor anchor :volume (getf page :volume))
               (missing)))))
      ((not (index-snapshot-p index)) (values nil nil))
      ((equal kind "file")
       (if (or (gethash target (index-files index))
               (and cover (uiop:string-suffix-p target "/**")
                    (loop for f being the hash-keys of (index-files index)
                          thereis (file-cover-p target f))))
           (list :label target :source target)
           (missing)))
      (t
       (let ((hits (gethash (cons kind target) (index-records index))))
         (cond ((not hits) (missing))
               ((cdr hits)
                (values nil (format nil "Ambiguous ~a ~s. Qualify with ~{~a~^ or ~}"
                                    kind target (mapcar (lambda (r) (getf r :owner)) hits))))
               (t (car hits))))))))

(defun cover-ref (cover)
  (multiple-value-bind (kind target) (split-first #\: cover)
    (list :kind kind :target target :raw cover)))

(defun covers (page)
  (let ((items (field page "covers")))
    (if (listp items) (remove-if-not #'stringp items) nil)))

(defun position-of-cover (page cover)
  (position-if (lambda (line) (search cover line)) (getf page :raw-lines)))

(defun page-issues (page index &key stale)
  "Check inline references, ownership declarations and cross-page links."
  (let ((issues (copy-list (getf page :diagnostics))))
    (when (cdr (gethash (page-id page) (index-pages index)))
      (push (list :line 2 :column 1 :code "S1" :message "Duplicate page id" :severity :error) issues))
    (flet ((check-ref (ref cover)
             (let ((kind (getf ref :kind)) (target (getf ref :target)))
               (multiple-value-bind (record reason)
                   (if (and target (plusp (length target)))
                       (resolve-reference index kind target :cover cover)
                       (values nil "Expected kind:name"))
                 (when (and (not record) reason)
                   (push (list :line (or (getf ref :line)
                                         (position-of-cover page (getf ref :raw)) 1)
                               :column (getf ref :column 1)
                               :code (if cover "S6" "S3") :message reason
                               :severity (if (and stale (not (equal "link" kind))) :warning :error))
                         issues))))))
      (dolist (r (getf page :refs)) (check-ref r nil))
      (dolist (c (covers page)) (check-ref (cover-ref c) t)))
    (stable-sort issues #'< :key (lambda (d) (getf d :line)))))

(defun source-refs (page index)
  ;; Cite inline references as well as explicit covers. The generated shortcut
  ;; list links each command too. All the key labels come from the stock map.
  (let ((refs (loop for r in (append (mapcar #'cover-ref (covers page)) (getf page :refs))
                    unless (member (getf r :kind) '("anchor" "link") :test #'equal)
                      collect r)))
    (when (and (equal (page-id page) "bindings") (page-has-anchor-p page "stock"))
      (setf refs (append (index-bound-keys index) refs)))
    (when (find "key" refs :key (lambda (r) (getf r :kind)) :test #'equal)
      (push (cover-ref "sym:generix.session:*global-keymap*") refs))
    refs))

(defun source-query (query)
  ;; Resolve a repository path, optionally at a specific source line.
  (let ((raw (if (starts-with "file:" query) (subseq query 5) query)))
    (when (find #\/ raw)
      (multiple-value-bind (path suffix) (split-first #\: raw)
        (when (and (find #\/ path)
                   (or (not suffix) (and (plusp (length suffix)) (every #'digit-char-p suffix))))
          (values (if (some (lambda (prefix) (starts-with prefix path)) '("apps/" "lisp/" "c/"))
                      (concatenate 'string "generix/" path)
                      path)
                  (and suffix (parse-integer suffix))))))))

(defun which-pages (pages query &optional (index (make-index pages)) evidence)
  "Match a file, file:line, bare symbol or typed reference. Whole-file
citations also match individual lines. Use published ranges without a snapshot."
  (multiple-value-bind (file line) (source-query query)
    (labels ((in-range (start end)
               (or (not line) (not start) (<= start line (or end start))))
             (match (ref)
               (let ((kind (getf ref :kind)) (target (getf ref :target)))
                 (and target
                      (or (string-equal (format nil "~a:~a" kind target) query)
                          (and (member kind '("sym" "cli" "cmd" "protocol" "mcp" "glish") :test #'equal)
                               (string-equal query target))
                          (and file
                               (if (equal "file" kind)
                                   (file-cover-p target file)
                                   (let ((r (resolve-reference index kind target)))
                                     (and (equal file (getf r :source))
                                          (in-range (getf r :source-line) (getf r :source-end))))))))))
             (published (page)
               (let* ((rows (cdr (assoc (page-id page) evidence :test #'equal)))
                      (row (and file (assoc file rows :test #'equal))))
                 (and row (or (second row)
                              (some (lambda (c) (in-range (first c) (second c))) (cddr row)))))))
      (remove-if-not (lambda (page)
                       (or (some #'match (source-refs page index)) (published page)))
                     pages))))

(defun visible-layer-p (layer reader)
  (or (member layer '(:user :common)) (eq reader :designer)
      (and (eq reader :hacker) (eq layer :hacker))))

(defun map-inline (fn page line)
  ;; Parser coordinates refer to the original line. Substitution must be
  ;; single-pass so display text cannot be mistaken for another reference.
  (let ((at 0) (text (getf line :text)))
    (dolist (ref (getf page :refs))
      (when (eql (getf line :line) (getf ref :line))
        (let ((pos (1- (getf ref :column))))
          (when (< at pos) (funcall fn (subseq text at pos) nil))
          (funcall fn (getf ref :raw) ref)
          (setf at (+ pos (length (getf ref :raw)))))))
    (when (< at (length text)) (funcall fn (subseq text at) nil))))

(defun render-text (page index &optional (reader :user))
  "Render a page as Markdown at cumulative USER, HACKER or DESIGNER depth."
  (with-output-to-string (out)
    (dolist (line (getf page :lines))
      (when (visible-layer-p (getf line :layer) reader)
        (map-inline
         (lambda (text ref)
           (let ((record (when ref (resolve-reference index (getf ref :kind) (getf ref :target)))))
             (write-string (or (getf ref :label) (getf record :label) text) out)))
         page line)
        (terpri out)))))
