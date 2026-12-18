(in-package #:generix-handbook)

(defstruct (index (:constructor %make-index))
  (records (make-hash-table :test #'equalp))
  (files (make-hash-table :test #'equal))
  (pages (make-hash-table :test #'equal))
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
               (list :label (field page "label") :page id :anchor anchor)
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

(defun matches-file-p (query cover index)
  (multiple-value-bind (kind target) (split-first #\: cover)
    (and target
         (if (equal "file" kind)
             (file-cover-p target query)
             (equal query (getf (resolve-reference index kind target) :source))))))

(defun which-pages (pages query &optional (index (make-index pages)))
  "Return pages that cover a file, bare symbol or typed reference, in input order."
  (let* ((raw (if (starts-with "file:" query) (subseq query 5) query))
         (file (when (find #\/ raw)
                 (let ((path (split-first #\: raw)))
                   (if (or (starts-with "apps/" path) (starts-with "lisp/" path)
                           (starts-with "c/" path))
                       (concatenate 'string "generix/" path) path)))))
    (remove-if-not
     (lambda (page)
       (some (lambda (c)
               (or (string-equal c query)
                   (and (starts-with "sym:" c) (string-equal query (subseq c 4)))
                   (and file (matches-file-p file c index))))
             (covers page)))
     pages)))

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
