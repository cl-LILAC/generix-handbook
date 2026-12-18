(in-package #:generix-handbook)

;; Local preview interchange only. Strings, positive integers, arrays and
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

(defun preview-line (page line index)
  (let ((parts nil))
    (map-inline
     (lambda (text ref)
       (if ref
           (let* ((kind (getf ref :kind)) (target (getf ref :target))
                  (record (resolve-reference index kind target)))
             (push (list :kind kind :target target
                         :label (or (getf ref :label) (getf record :label) text)
                         :source (getf record :source)
                         :source-line (getf record :source-line)
                         :doc (getf record :doc) :owner (getf record :owner)
                         :chords (coerce (getf record :chords) 'vector))
                   parts))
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

(defun preview-data (pages index snapshot)
  (check-figures pages)
  (list :schema "generix-handbook-preview/1" :repos (getf snapshot :sources)
        :files (bundled-files pages) :widgets (captured-widgets)
        :pages (map 'vector
                    (lambda (page)
                      (list :id (page-id page) :label (field page "label")
                            :title (field page "title") :part (field page "part")
                            :status (field page "status") :precis (field page "precis")
                            :examples (coerce (examples-for (page-id page)) 'vector)
                            :figures (preview-figures (page-id page))
                            :lines (map 'vector (lambda (l) (preview-line page l index))
                                        (getf page :lines))))
                    pages)))

(defun write-preview (pages index snapshot &key html)
  (let ((data (preview-data pages index snapshot)))
    (write-atomically (at-root "build/handbook.json")
      (lambda (out) (emit-json data out) (terpri out)))
    (when html
      (write-book pages index snapshot (getf data :widgets))
      (write-atomically (at-root "build/index.html")
        (lambda (out)
          (flet ((asset (name)
                   (write-string (uiop:read-file-string (at-root name) :external-format :utf-8) out)))
            (asset "preview/head.html")
            (embed-figures out)
            (write-line "<script id=\"data\" type=\"application/json\">" out)
            (emit-json data out)
            (write-line "</script><script>" out)
            (asset "preview/reader.js")
            (write-line "</script></body></html>" out)))))
    (format t "~a~%" (at-root (if html "build/index.html" "build/handbook.json")))))
