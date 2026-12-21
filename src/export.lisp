(in-package #:generix-handbook)

;; Shared by the offline HTML and native readers. Strings, positive integers, arrays and
;; objects suffice. Escape HTML delimiters for inclusion in a script element.
(defun json-string (s out)
  (write-char #\" out)
  (loop for ch across s do
    (case ch
      (#\" (write-string "\\\"" out))
      (#\\ (write-string "\\\\" out))
      (t (if (or (< (char-code ch) 32) (find ch "<>&"))
             (format out "\\u~4,'0x" (char-code ch))
             (write-char ch out)))))
  (write-char #\" out))

(defun emit-json (value out)
  (etypecase value
    (null (write-string "null" out))
    (string (json-string value out))
    (integer (princ value out))
    (keyword (json-string (string-downcase value) out))
    (vector (write-char #\[ out)
            (loop for element across value for i from 0
                  do (unless (zerop i) (write-char #\, out))
                     (emit-json element out))
            (write-char #\] out))
    (cons (write-char #\{ out)
          (loop for (key datum) on value by #'cddr for i from 0
                do (unless (zerop i) (write-char #\, out))
                   (emit-json key out) (write-char #\: out) (emit-json datum out))
          (write-char #\} out))))

(defun preview-line (page line index included)
  (let ((parts nil))
    (map-inline
     (lambda (text ref)
       (if ref
           (let* ((kind (getf ref :kind)) (target (getf ref :target))
                  (record (resolve-reference index kind target)))
             ;; A one-volume reader cannot navigate outside its own data.
             (if (and (equal kind "link")
                      (not (find (getf record :page) included :key #'page-id :test #'equal)))
                 (push (format nil "~A (in ~A)" (or (getf ref :label) (getf record :label))
                               (getf (volume-by-id (getf record :volume)) :label)) parts)
                 (push (list :kind kind :target target
                         :label (or (getf ref :label) (getf record :label) text)
                         :source (getf record :source)
                         :source-line (getf record :source-line)
                         :doc (getf record :doc) :owner (getf record :owner)
                         :chords (coerce (getf record :chords) 'vector))
                       parts)))
           (push text parts)))
     page line)
    (list :layer (getf line :layer) :kind (getf line :kind)
          :line (getf line :line) :parts (coerce (nreverse parts) 'vector))))

(defun preview-figures (id)
  (coerce
   (loop for (chapter anchor . figures) in *figures* when (equal chapter id)
         collect (list :anchor anchor
                       :images (map 'vector (lambda (row)
                                             (destructuring-bind (name title caption) row
                                               (list :name name :title title :caption caption)))
                                    figures)))
   'vector))

(defun full-edition-p (pages)
  (every (lambda (volume) (volume-pages volume pages)) *volumes*))

(defun preview-data (pages index snapshot &key edition-manuals)
  (check-figures pages)
  (when (or (find "windows" pages :key #'page-id :test #'equal)
            (find "dividing" pages :key #'page-id :test #'equal))
    (load (at-root "src/tiles.lisp")))
  (let ((ids (mapcar #'page-id pages)))
    (when (intersection '("editor" "nyxt" "attention" "services") ids :test #'equal)
      (load (at-root "src/lessons.lisp"))))
  (let* ((catalog (reference-catalog pages index snapshot :cited-only (not (full-edition-p pages))))
         ;; A standalone copy cut from a full edition keeps the same aliases.
         ;; Overlapping citations must not silently reroute global names.
         (manuals (or edition-manuals (manual-index pages catalog))))
    (list :schema "generix-handbook-preview/2" :repos (getf snapshot :sources)
        :routes (reading-routes pages)
        :recordings (when (find-package :generix-handbook.lessons)
                      (uiop:symbol-call :generix-handbook.lessons :recordings (mapcar #'page-id pages)))
        :volumes (coerce (loop for v in *volumes*
                               for chapters = (volume-pages v pages)
                               when chapters collect
                                 (list :id (getf v :id) :label (getf v :label)
                                       :title (getf v :title) :intro (getf v :intro)
                                       :start (page-id (first chapters)))) 'vector)
        :files (bundled-files pages)
        :catalog catalog
        :shortcuts (if (find "bindings" pages :key #'page-id :test #'equal)
                       (stock-shortcuts snapshot) #())
        :layout (if (find "windows" pages :key #'page-id :test #'equal)
                    (uiop:symbol-call :generix-handbook :tile-frames :windows)
                    #())
        :moves (if (find "dividing" pages :key #'page-id :test #'equal)
                   (uiop:symbol-call :generix-handbook :tile-frames :dividing)
                   #())
        :strikes (if (find "colophon" pages :key #'page-id :test #'equal)
                     *fallback-strikes* #())
        :widgets (if (find "studio-anatomy" pages :key #'page-id :test #'equal)
                     (captured-widgets) #())
        :pages (map 'vector
                    (lambda (page)
                      (list :id (page-id page) :label (field page "label")
                            :volume (getf page :volume) :group (volume-group page)
                            :verified (field page "verified")
                            :verification (verification-state page (getf snapshot :sources) index)
                            :title (field page "title") :part (field page "part")
                            :status (field page "status") :precis (field page "precis")
                            :aliases (manual-names manuals (page-id page))
                            :covers (coerce (covers page) 'vector)
                            :examples (coerce (examples-for (page-id page)) 'vector)
                            :figures (preview-figures (page-id page))
                            :lines (map 'vector (lambda (l) (preview-line page l index pages))
                                        (getf page :lines))))
                    pages))))

(defun write-reader (path pages data)
  (write-atomically (at-root path)
    (lambda (out)
      (flet ((asset (name)
               (write-string (uiop:read-file-string (at-root name) :external-format :utf-8) out)))
        (asset "preview/head.html")
        (embed-figures out pages)
        (write-line "<script id=\"data\" type=\"application/json\">" out)
        (emit-json data out)
        (write-line "</script><script>" out)
        (asset "preview/reader.js")
        (write-line "</script></body></html>" out)))))

(defun write-preview (pages index snapshot &key html)
  (let ((data (preview-data pages index snapshot)))
    (write-atomically (at-root "build/handbook.json")
      (lambda (out) (emit-json data out) (terpri out)))
    (when html
      (write-evidence pages index snapshot)
      (when (full-edition-p pages)
        (write-reference (getf data :catalog) pages (getf snapshot :sources)))
      (write-reader "build/index.html" pages data)
      (loop for volume in *volumes* for chapters = (volume-pages volume pages)
            when chapters do
              (write-book volume chapters index snapshot (getf data :widgets))
              ;; Preserve the public, standalone Studio download.
              (when (equal "chroma" (getf volume :id))
                (write-reader "build/chroma.html" chapters
                              (preview-data chapters index snapshot
                                            :edition-manuals (manual-index pages (getf data :catalog)))))))
    (format t "~a~%" (at-root (if html "build/index.html" "build/handbook.json")))))
