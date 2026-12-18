;;;; Run from the Handbook root in a separate SBCL:
;;;;   sbcl --noinform --no-sysinit --no-userinit --script tests/definitions.lisp
;;;; Uses only trusted example strings, private registries and temporary files.
;;;; No service startup, external binary resolution, guest launch or daemon client.
(require :asdf)
(let ((*compile-verbose* nil) (*load-verbose* nil))
  (flet ((load-project (variable fallback asd system)
           (let ((dir (uiop:ensure-directory-pathname (or (uiop:getenvp variable) fallback))))
             (asdf:load-asd (truename (merge-pathnames asd dir)))
             (asdf:load-system system))))
    (load-project "LILAC_OS_DIR" "../lilac-os/" "cl-lblm.asd" :cl-lblm)
    (load-project "LILAC_INIT_DIR" "../lilac-init/" "cl-init.asd" :cl-init)))

(defparameter *unit-example* "[Service]
Type=notify
ExecStart=/example/report-index --foreground
Restart=on-failure
RestartSec=2s")
(defparameter *manifest-example* "(:name :report-index
 :command (\"/example/report-index\" \"--foreground\")
 :autostart nil
 :restart-policy :on-failure
 :backoff-seconds 2
 :readiness (:path \"/example/run/index.sock\")
 :readiness-timeout 8)")
(defparameter *guest-example* "(:name :report-viewer
 :command (\"/usr/bin/example-viewer\" \"/reports/today.txt\")
 :network-p nil
 :ro-paths ((\"/example/reports\" \"/reports\"))
 :env ((\"REPORT_MODE\" \"preview\")))")

(defun check-key-guide (page keys &rest examples)
  ;; Compare plain text. Never read Lisp from the Handbook.
  (let* ((text (uiop:read-file-string (format nil "pages/system/~A.md" page)))
         (prefix "- `:") (n (length prefix))
         (documented
           (loop for line in (uiop:split-string text :separator '(#\Newline))
                 when (uiop:string-prefix-p prefix line)
                   collect (subseq line n (position #\` line :start n))))
         (expected (mapcar #'string-downcase keys)))
    (dolist (example examples) (assert (search example text)))
    (assert (equal (sort documented #'string<) (sort expected #'string<)))
    (format t "~&[PASS] ~A covers ~D keys and matches the examples.~%" page (length keys))))

(defun write-example (path text)
  (with-open-file (out path :direction :output :if-exists :supersede :if-does-not-exist :create)
    (write-line text out)))

(in-package #:cl-init)

(defun check-example-service (directory)
  (let* ((*services* (make-hash-table :test #'eq))
         (*log-ring* (make-log-ring))
         (*console-log-stream* nil)
         (*log-event-hook* nil)
         (file (merge-pathnames "50-report-index.lisp" directory))
         (defaults (%validate-manifest-entry '(:name :report-index :command ("/example/report-index")
                                                :auto-start nil)))
         (edited (with-input-from-string (s cl-user::*manifest-example*)
                   (first (%parse-manifest-stream s)))))
    (cl-user::check-key-guide "service-manifests" (loop for (k nil) on defaults by #'cddr collect k)
                              cl-user::*unit-example* cl-user::*manifest-example*)
    (assert (and (getf defaults :autostart) (eq :immediate (getf defaults :readiness))
                 (= 15 (getf defaults :readiness-timeout)) (= 5 (getf defaults :max-restarts))
                 (= 0.5 (getf defaults :backoff-seconds))))
    (assert (handler-case
                (progn (%validate-manifest-entry (list* :readiness-timeout 0 edited)) nil)
              (error (e) (search "readiness-timeout" (princ-to-string e)))))
    (assert (zerop (hash-table-count *services*)))
    (flet ((reload-example () (reload-service-manifests :path nil :dir directory)))
      (multiple-value-bind (translated warnings)
          (cl-lblm::translate-systemd-unit (cl-lblm::parse-systemd-unit cl-user::*unit-example*)
                                          :name "report-index.service" :resolve-command-p nil)
        (assert (some (lambda (line) (search "sd_notify" line)) warnings))
        (let ((initial (%validate-manifest-entry translated)))
          (assert (and (eq :report-index (getf initial :name))
                       (eq :immediate (getf initial :readiness))
                       (not (getf initial :autostart))
                       (equal (getf edited :command) (getf initial :command))
                       (= 2 (getf initial :backoff-seconds))
                       (eq :on-failure (getf initial :restart-policy)))))
        (cl-user::write-example file (prin1-to-string translated)))
      (assert (equal '(:report-index) (getf (reload-example) :added)))
      (cl-user::write-example file cl-user::*manifest-example*)
      (assert (equal '(:report-index) (getf (reload-example) :updated)))
      (let ((svc (find-service :report-index)))
        (assert (and (null (service-pid svc)) (null (service-autostart svc))
                     (= 8 (service-readiness-timeout svc))
                     (equal '(:path "/example/run/index.sock") (service-readiness svc))))
        (setf (service-state svc) :waiting)
        (assert (equal '(:report-index) (getf (reload-example) :skipped-active)))
        (delete-file file)
        (assert (= 1 (getf (reload-example) :total)))
        (assert (eq svc (find-service :report-index)))))
    ;; Simulate time without waiting. Neither case has a process or a PID.
    ;; A regular file is sufficient evidence for the :path readiness gate.
    (let ((sup (make-supervisor :reap-orphans-p nil))
          (marker (merge-pathnames "index.marker" directory)))
      (dolist (case '(:absent :present))
        (let ((svc (%descriptor->service edited)))
          (assert (and (null (service-pid svc)) (null (service-process svc))))
          (setf (service-state svc) :starting
                (service-readiness svc) (list :path (namestring marker))
                (%service-readiness-deadline svc) 8)
          (%check-service-readiness sup svc 4)
          (assert (eq :starting (service-state svc)))
          (ecase case
            (:absent
             (%check-service-readiness sup svc 8)
             (assert (eq :backoff (service-state svc)))
             (assert (eq :readiness-timeout (getf (service-last-fault svc) :reason))))
            (:present
             (cl-user::write-example marker "ordinary file")
             (%check-service-readiness sup svc 5)
             (assert (and (service-ready-p svc) (eq :running (service-state svc)))))))))
    (format t "~&[PASS] Absent at 8 -> backoff. Ordinary file at 5 -> running.~%")
    (format t "~&[PASS] report-index  immediate -> path, 8 seconds. Reload added, updated, skipped, retained.~%")))

(in-package #:cl-lblm)

(defun check-example-guest (directory)
  (let* ((*foreign-guests* (make-hash-table :test #'eq))
         (file (merge-pathnames "report-viewer.sexp" directory)))
    (cl-user::check-key-guide "guests" *guest-spec-allowed-keys* cl-user::*guest-example*)
    (flet ((plan (guest)
             (plan-foreign-guest-launch guest :home "/example/home" :runtime-dir "/example/runtime"
                                        :display nil :wayland-display "wayland-test" :check-binaries nil)))
      (let* ((defaults (%guest-build-from-plist '(:name :sample :command ("/example/view")) "sample"))
             (args (guest-plan-argv (plan defaults))))
        (assert (and (eq :native (guest-runtime defaults)) (eq :strict (guest-tier defaults))
                     (guest-network-p defaults) (guest-wayland-p defaults)
                     (member "--share-net" args :test #'equal))))
      (cl-user::write-example file (format nil "~A~%(:name :bad :command (~S) :network nil)"
                                           cl-user::*guest-example* "/example/view"))
      (assert (handler-case (progn (load-foreign-guest-spec file) nil)
                (guest-launch-error (e) (search "Unknown key" (princ-to-string e)))))
      (assert (null (list-foreign-guests)))
      (cl-user::write-example file cl-user::*guest-example*)
      (let* ((guest (first (load-foreign-guest-spec file)))
             (preview (plan guest))
             (argv (guest-plan-argv preview)))
        (assert (and (equal :report-viewer (guest-name guest))
                     (equal "/usr/bin/bwrap" (first argv))
                     (member "--unshare-all" argv :test #'equal)
                     (not (member "--share-net" argv :test #'equal))
                     (search '("--ro-bind" "/example/reports" "/reports") argv :test #'equal)
                     (search '("--setenv" "REPORT_MODE" "preview") argv :test #'equal)
                     (member "/example/runtime/wayland-test" argv :test #'equal)
                     (equal '("--" "/usr/bin/example-viewer" "/reports/today.txt") (last argv 3))
                     (null (guest-plan-cgroup preview))))
        (format t "~&[PASS] report-viewer  strict, no --share-net, read-only reports.~%")))))

(in-package #:cl-user)
(ensure-directories-exist "build/")
(let ((directory (uiop:ensure-directory-pathname
                  (sb-posix:mkdtemp (namestring (merge-pathnames "build/definitions-XXXXXX" (truename ".")))))))
  (unwind-protect
       (progn (cl-init::check-example-service directory)
              (cl-lblm::check-example-guest directory))
    (uiop:delete-directory-tree directory :validate t)))
