(in-package #:generix-handbook)

(defun test-targeted-lint ()
  ;; Exercise the same entry point as a path argument or an editor pipe.
  (let* ((path (namestring (at-root "pages/agents/session-focus.md")))
         (text (uiop:read-file-string path :external-format :utf-8)))
    (flet ((lint (&rest files)
             (let* ((pages (page-list files))
                    (index (targeted-lint-index pages nil)))
               (loop for page in pages append (page-issues page index)))))
      (assert (null (lint path)))
      (with-input-from-string (*standard-input*
                               (format nil "~A~%[[windows]] [[session-focus#draft]] {#draft}~%" text))
        (assert (null (lint "-"))))
      (with-input-from-string (*standard-input* (format nil "~A~%[[windows#missing-anchor-test]]~%" text))
        (let ((issues (lint "-")))
          (assert (and (= 1 (length issues)) (equal "S3" (getf (first issues) :code))))))
      (with-input-from-string (*standard-input* "No page header")
        (assert (find "S1" (lint "-") :test #'equal :key (lambda (i) (getf i :code)))))
      (with-input-from-string (*standard-input* text)
        (assert (find "Duplicate page id" (lint "-" path)
                      :test #'equal :key (lambda (i) (getf i :message))))))))

(defun run-resolver-tests ()
  (test-targeted-lint)
  (let* ((base (parse-page "---
id: intro
title: Working with a machine
label: Intro
precis: Learn how to patch a palette.
reader: both
status: draft
part: apps
order: 2
covers:
  - file:generix/apps/chroma/**
  - cmd:open-chroma
  - app:gbc-studio
  - sym:defchroma-program
  - mcp:chroma_eval
---
# Working with a machine
Launch with {key:open-meta-run}. {#no-libsameboy}
## Under the hood
Run the lava-floor example.
## System design
Inspect the writer."))
         (other (list :meta '(("id" . "guide") ("label" . "Guide"))
                      :refs '((:kind "anchor" :target "patch"))))
         (pages (list base other))
         (snapshot '(:files ("generix/apps/chroma/x.lisp" "generix/apps/gbc-studio/y.lisp")
                     :records ((:kind "sym" :name "read-value" :owner "a" :label "first")
                               (:kind "sym" :name "read-value" :owner "b" :label "second")
                               (:kind "key" :name "open-meta-run" :label "Super+Space")
                               (:kind "key" :name "open-meta-run !" :label "Super+r")
                               (:kind "cmd" :name "open-chroma" :source "generix/other.lisp"
                                :source-line 8 :source-end 14)
                               (:kind "mcp" :name "chroma_eval" :owner "gbc" :label "Evaluate"))))
         (index (make-index pages snapshot)))
    (assert (null (getf base :diagnostics)))
    (assert (equal (list base) (which-pages pages "key:open-meta-run" index)))
    (assert (not (resolve-reference index "sym" "read-value")))
    (assert (search "Ambiguous" (nth-value 1 (resolve-reference index "sym" "read-value"))))
    (assert (equal "second" (getf (resolve-reference index "sym" "b:read-value") :label)))
    (assert (equal "Super+r" (getf (resolve-reference index "key" "open-meta-run !") :label)))
    (assert (resolve-reference index "mcp" "gbc/chroma_eval"))
    (assert (resolve-reference index "link" "guide#patch"))
    (assert (null (resolve-reference index "link" "guide#typo")))
    (assert (resolve-reference index "file" "generix/apps/chroma/**" :cover t))
    (assert (not (resolve-reference index "file" "generix/apps/chroma/**")))
    (assert (not (resolve-reference index "file" "generix/../../secrets")))
    (assert (not (which-pages pages "apps/chromatography/other.lisp" index)))
    (assert (not (which-pages pages "generix/other.lisp:15" index)))
    (assert (equal (list base) (which-pages pages "file:generix/other.lisp:14" index)))
    (let ((offline (make-index pages))
          (rows '(("intro" ("generix/lisp/other.lisp" nil (8 14 "cmd:demo")))
                  ("guide" ("lilac-os/lisp/build.lisp" :whole)))))
      (assert (equal (list base) (which-pages pages "lisp/other.lisp:8" offline rows)))
      (assert (null (which-pages pages "lisp/other.lisp:7" offline rows)))
      (assert (equal (list other) (which-pages pages "lilac-os/lisp/build.lisp:7" offline rows))))
    (dolist (q '("apps/chroma/x.lisp:3" "generix/other.lisp" "defchroma-program"
                 "app:gbc-studio" "mcp:chroma_eval"))
      (assert (equal (list base) (which-pages pages q index))))
    (let ((user (render-text base index)) (hacker (render-text base index :hacker))
          (designer (render-text base index :designer)))
      (assert (search "Super+Space" user))
      (assert (not (search "Under the hood" user)))
      (assert (search "lava-floor" hacker))
      (assert (not (search "System design" hacker)))
      (assert (search "System design" designer))
      (assert (not (search "{#no-libsameboy}" designer))))
    (let ((errors (page-issues base index))
          (warnings (page-issues base index :stale t)))
      (assert (and errors (every (lambda (d) (eq :error (getf d :severity))) errors)))
      (assert (and warnings (every (lambda (d) (eq :warning (getf d :severity))) warnings))))
    (let ((json (with-output-to-string (out)
                  (emit-json (list :example "</script> & \"quotes\"" :items #("α")) out))))
      (assert (not (find #\< json)))
      (assert (search "α" json))
      (assert (search "\\\"" json)))
    t))
