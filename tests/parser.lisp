(in-package #:generix-handbook)

(defun run-parser-tests ()
  (let ((header "---
id: first-page
title: \"Start: \\\"Here\\\"\"
label: 'It''s here'
precis: A page
reader: both
status: draft
part: desktop
order: 2
covers:
  - cmd:start
  - sym:pkg:name
aliases: [start, \"go, now\"]
---
# Start: \"Here\"
"))
    (labels ((parse (body) (parse-page (concatenate 'string header body)))
             (issues (body) (getf (parse body) :diagnostics))
             (fails (code body)
               (assert (find code (issues body) :test #'equal
                                  :key (lambda (item) (getf item :code))))))
      (let* ((page (parse "Go {key:start 2|two} `Ctrl+x {cmd:hidden}` \\{cmd:literal}
## Under the hood
```lisp try id=start live scope=setting:color
## See also
{cmd:hidden} [[oops]]
```
{sym:pkg:name} {#place}
## System design
``a`{cmd:hidden}``
## See also
[[first-page#place|Place]]"))
             (refs (getf page :refs))
             (meta (getf page :meta))
             (lines (getf page :lines)))
        (assert (null (getf page :diagnostics)))
        (assert (equal (cdr (assoc "label" meta :test #'equal)) "It's here"))
        (assert (equal (cdr (assoc "aliases" meta :test #'equal)) '("start" "go, now")))
        (assert (equal (cdr (assoc "covers" meta :test #'equal)) '("cmd:start" "sym:pkg:name")))
        (assert (equal (mapcar (lambda (ref) (getf ref :target)) refs)
                       '("start 2" "pkg:name" "place" "first-page#place")))
        (assert (equal (getf (first refs) :raw) "{key:start 2|two}"))
        (assert (equal (getf (fourth refs) :label) "Place"))
        (assert (= 16 (getf (first refs) :line)))
        (assert (= 4 (getf (first refs) :column)))
        (assert (eq :code (getf (fifth lines) :kind)))
        (assert (equal (mapcar (lambda (line) (getf line :layer)) lines)
                       '(:user :user :hacker :hacker :hacker :hacker :hacker :hacker
                         :designer :designer :common :common))))
      (assert (null (issues "Meta-Run Super-Workbench {kbd:Ctrl+Alt+F2} `just`")))
      (assert (equal "text" (getf (second (getf (parse (format nil "text~C~%" #\Return))
                                                :lines)) :text)))
      (assert (eq :warning (getf (first (issues "really")) :severity)))
      (dolist (text '("Ctrl+Alt+F2" "Super-Print" "C-x")) (fails "HS01" text))
      (fails "HS03" "just")
      (fails "S2" "## System design
## Under the hood")
      (fails "S2" "# ")
      (fails "S2" "broken {app:x")
      (fails "S3" "{app:}")
      (fails "S3" "{unknown:id}")
      (fails "S3" "{#bad} here")
      (fails "S3" "{#same}
{#same}")
      (fails "S4" "[[missing#]]")
      (fails "S5" "```text")
      (dolist (attrs '("id=x live" "id=x live scope=other" "id=x sandbox=1"
                       "id=x id=y" "id=invalid_id" "live scope=snippet"))
        (fails "S5" (format nil "```lisp try ~A~%```" attrs)))
      (fails "S5" "```lisp try id=a
```
```lisp try id=a
```")
      (dolist (extra '("id: duplicate" "requires: [broken" "type: unknown" "verified: yesterday"
                       "requires: scalar" "stale: \"unterminated"))
        (let* ((text (concatenate 'string (subseq header 0 4) extra (subseq header 3)))
               (issue (first (getf (parse-page text) :diagnostics))))
          (assert (equal "S1" (getf issue :code)))
          (assert (eq :error (getf issue :severity)))))
      (assert (getf (parse-page "") :diagnostics))
      t)))
