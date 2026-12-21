;;;; From the Handbook root, run in a separate SBCL with trusted LILAC OS sources.
;;;; Only parser, naming, formatting and metadata functions. No backend or dispatch.
(require :asdf)
(let ((*compile-verbose* nil) (*load-verbose* nil)
      (dir (uiop:ensure-directory-pathname (or (uiop:getenvp "LILAC_OS_DIR") "../lilac-os/"))))
  (asdf:load-asd (truename (merge-pathnames "cl-lblm.asd" dir)))
  (asdf:load-system :cl-lblm))

(in-package #:cl-lblm)

(defun predict-save (status args)
  (let ((options (parse-ctl-args args)))
    (assert (eq :world (getf options :command)))
    (assert (eq :save (getf options :subcommand)))
    (list (%world-base status (getf options :base))
          (or (getf options :id) (%next-world-id status)))))

(defun printed-world (sub data)
  (with-output-to-string (out) (%ctl-print-world sub data out)))

(defun check-next-login ()
  (let* ((page (uiop:read-file-string "pages/system/next-login.md" :external-format :utf-8))
         (status '(:running "gen-010" :active "gen-011" :known-good "gen-011"
                   :ids ("gen-009" "gen-010" "gen-011")))
         ;; Alternatives from the same initial inventory. No name is reserved.
         (plans (mapcar (lambda (args) (predict-save status args))
                        '(("world" "save")
                          ("world" "save" "--base" "gen-011")
                          ("world" "save" "--base" "gen-009"))))
         (parent (first (first plans)))
         (child (second (first plans)))
         (digest (make-string 64 :initial-element #\a))
         (manifest (list :id child :slot :desktop :parent parent :parent-sha256 digest
                         :os-snapshot "os-004"))
         (receipt (list* :origin :local (copy-list manifest)))
         (meta (world-manifest-metadata manifest receipt))
         (rows (list '(:id "gen-009" :scope :system :metadata (:origin :verified)
                       :description "Old release")
                     '(:id "gen-010" :scope :system :metadata (:origin :verified)
                       :description "First login" :running-p t)
                     '(:id "gen-011" :scope :system :metadata (:origin :verified)
                       :description "Current default" :active-p t :known-good-p t)
                     (list :id child :scope :user :metadata meta
                           :description (format nil "Saved from ~A" parent)))))
    (assert (equal plans '(("gen-010" "gen-012") ("gen-011" "gen-012") ("gen-009" "gen-012"))))
    (assert (equal (predict-save status '("world" "save" "--id" "custom"))
                   '("gen-010" "custom")))
    (assert (eq :error (getf (parse-ctl-args '("world" "save" "gen-009")) :command)))
    (assert (equal parent (getf meta :parent)))
    (flet ((check-listing (text)
             (assert (search (format nil "~%```text~%~A```~%" text) page))
             (write-string text)))
      (check-listing (printed-world :status status))
      (check-listing (printed-world :list rows))
      (check-listing (with-output-to-string (out)
                       (dolist (plan plans)
                         (destructuring-bind (base id) plan
                           (format out "~A  ~A" base (printed-world :save (list :id id))))))))
    ;; The host now includes the running flag alongside active and known-good.
    (let ((changed (printed-world :list
                                  (loop for row in rows for i from 1
                                        for copy = (copy-list row)
                                        do (setf (getf copy :running-p) (= i 3))
                                        collect copy))))
      (assert (not (equal (printed-world :list rows) changed)))
      (let ((row (find-if (lambda (line) (search "gen-011" line))
                          (uiop:split-string changed :separator '(#\Newline)))))
        (assert (search "running,known-good" row))
        (assert (not (search "next-login" row)))))
    (let* ((text (printed-world :epoch (list* :id child meta)))
           (heading (subseq text 0 (position #\Newline text))))
      (assert (search heading page)))
    (dolist (change (list (list :parent "gen-009")
                          (list :parent-sha256 (make-string 64 :initial-element #\b))))
      (let ((other (copy-list receipt)))
        (setf (getf other (first change)) (second change))
        (assert (handler-case (progn (world-manifest-metadata manifest other) nil)
                  (registry-error (condition)
                    (and (eq :verify (registry-error-stage condition))
                         (search "disagrees with delivery metadata"
                                 (registry-error-message condition))))))))
    (format t "~&[PASS] Three parents, one child name, two rejected ancestry mismatches.~%")))

(check-next-login)
