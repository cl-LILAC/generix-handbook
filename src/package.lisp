(defpackage #:generix-handbook
  (:use #:cl)
  (:export #:parse-page #:make-index #:resolve-reference #:page-issues
           #:render-text #:which-pages #:load-snapshot))
(in-package #:generix-handbook)

(defparameter *root* (uiop:pathname-parent-directory-pathname
                      (uiop:pathname-directory-pathname *load-truename*)))
(defun at-root (path) (merge-pathnames path *root*))
(defun repo-dir (env default)
  (uiop:ensure-directory-pathname (or (uiop:getenvp env) (at-root default))))

(defparameter *generix* (repo-dir "GENERIX_DIR" "../generix/"))
(defparameter *side2* (repo-dir "CL_SIDE2_DIR" "../cl-side2/"))
(defparameter *lilac-os* (repo-dir "LILAC_OS_DIR" "../lilac-os/"))
(defparameter *cache* (at-root "build/registry.sexp"))

(defun field (page key)
  (cdr (assoc key (getf page :meta) :test #'equal)))
(defun page-id (page) (field page "id"))
(defun starts-with (prefix string)
  (uiop:string-prefix-p prefix string))
(defun split-first (separator text)
  (let ((i (position separator text)))
    (if i (values (subseq text 0 i) (subseq text (1+ i))) text)))
(defun write-atomically (path writer)
  (ensure-directories-exist path)
  (uiop:with-temporary-file (:stream stream :pathname tmp
                            :directory (uiop:pathname-directory-pathname path)
                            :external-format :utf-8)
    (funcall writer stream)
    (finish-output stream)
    (uiop:rename-file-overwriting-target tmp path)))
