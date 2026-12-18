;;;; From a trusted Handbook checkout run "make trace-login".
;;;; Exercise LILAC's launch decisions against a private slot. No login, no
;;;; password, no socket, no live service. The spawn callback only records data.
(require :asdf)
(defparameter *login-os-source*
  (uiop:ensure-directory-pathname (or (uiop:getenvp "LILAC_OS_DIR") "../lilac-os/")))
(let ((*compile-verbose* nil) (*load-verbose* nil))
  (asdf:load-asd (truename (merge-pathnames "cl-lblm.asd" *login-os-source*)))
  (asdf:load-system :cl-lblm))
(in-package #:cl-lblm)

(defun trace-desktop-starts (directory config)
  (let* ((root (string-right-trim "/" (sb-ext:native-namestring directory)))
         (calls (make-array 0 :adjustable t :fill-pointer 0))
         (supervisor (getf config :user-supervisor))
         ;; The provider accepts an integer receipt from the test seam in
         ;; %session-spawn-child. No command is executed. Never reap these IDs.
         (provider
           (make-linux-session-provider
            :chown-p nil :generations-root root
            :spawn-fn (lambda (cmd &key uid env &allow-other-keys)
                        (1+ (vector-push-extend (list :uid uid :cmd cmd :env env) calls))))))
    (assert (and (eq :greeter (getf config :mode)) (getf config :manage-compositor)
                 (eq :desktop (getf config :generation-slot)) supervisor))
    (setf (getf config :generations-root) root
          (%session-provider-config provider) config)
    (flet ((stage (id)
             ;; Our fabricated slot can replace its default between logins.
             ;; Its descriptors contain no executable files or real images.
             (stage-os-generation :desktop id (list (format nil "~A/~A/desktop" root id))
                                  :root root :created-at 1 :set-known-good t))
           (arrive (session uid seat)
             (multiple-value-bind (cmd wd env id)
                 (%session-resolve-compositor-spec provider config uid)
               (assert (and id (uiop:string-prefix-p root (first cmd))))
               (let* ((home (format nil "~A/home-~D" root uid))
                      (runtime (format nil "~A/runtime-~D" root uid))
                      (user (format nil "reader~D" uid))
                      (rec (%make-session-record
                            :id session :uid uid :gid uid :user user :seat seat :home home
                            :runtime-dir runtime :metadata (list :desktop-generation id))))
                 ;; Follow the two calls in provider-login-session after it
                 ;; has resolved a user. Omit device setup and trial accounting.
                 (setf (%session-record-user-supervisor-pid rec)
                       (%session-ensure-user-supervisor provider user uid uid home "/bin/sh"
                                                        runtime session seat nil :extra-env env))
                 (%session-open-compositor provider rec cmd wd
                   (%session-merge-env-strings (getf config :compositor-env) env))
                 (setf (%session-record-state rec) :active
                       (gethash session (%session-records provider)) rec)
                 rec))))
      (stage "gen-010")
      (let* ((a (arrive "A" 4100 "seat0"))
             (b (progn (setf (%session-record-state a) :locked)
                       (stage "gen-011") (arrive "B" 4100 "seat1")))
             (c (arrive "C" 4200 "seat2")))
        (assert (= 5 (length calls)))
        (assert (equal '(1 1 4) (mapcar #'%session-record-user-supervisor-pid (list a b c))))
        (assert (equal '(2 3 5) (mapcar #'%session-record-compositor-pid (list a b c))))
        (assert (%session-other-active-for-uid-p provider 4100 "B"))
        (assert (not (%session-other-active-for-uid-p provider 4200 "C")))
        (assert (member (%session-user-world provider 4100) (list a b)))
        (assert (eq c (%session-user-world provider 4200)))
        ;; Validate the actual launch arguments and the exact environment
        ;; sent to the callback. A table row is printed for each new process.
        (with-output-to-string (out)
          (format out "Launch  Role          Login  Account  Generation~%")
          (loop for call across calls for n from 1
                for owner in (list a a b c c)
                for role in '(:supervisor :desktop :desktop :supervisor :desktop)
                for argv = (getf call :cmd)
                for vars = (getf call :env)
                for runtime = (%session-record-runtime-dir owner)
                for uid = (%session-record-uid owner)
                for session = (%session-record-id owner)
                for gen = (%session-world-id owner) do
            (assert (equal gen (if (<= n 2) "gen-010" "gen-011")))
            (assert (= uid (getf call :uid)))
            (dolist (pair (list (cons "XDG_RUNTIME_DIR" runtime) (cons "XDG_SESSION_ID" session)
                                (cons "LILAC_DESKTOP_GENERATION" gen)))
              (assert (member (format nil "~A=~A" (car pair) (cdr pair)) vars :test #'equal)))
            (ecase role
              (:supervisor
               (assert (equal supervisor (subseq argv 0 (length supervisor))))
               (assert (member (format nil "~A/cl-init.sock" runtime) argv :test #'equal)))
              (:desktop
               (assert (equal (first argv) (format nil "~A/~A/desktop" root gen)))
               (assert (member "XDG_SESSION_TYPE=wayland" vars :test #'equal))))
            (format out "~D       ~12A  ~A      ~D     ~A~%" n (string-downcase role) session uid gen)))))))

(ensure-directories-exist "build/")
(let* ((file (merge-pathnames "image/desktop/mkosi.extra/etc/lilac/session.sexp"
                              cl-user::*login-os-source*))
       (cfg (load-session-config :path (sb-ext:native-namestring (truename file))))
       (scratch (uiop:ensure-directory-pathname
                 (sb-posix:mkdtemp (sb-ext:native-namestring
                                    (merge-pathnames "build/login-XXXXXX" (truename ".")))))))
  (unwind-protect
       (write-string (trace-desktop-starts scratch cfg))
    (uiop:delete-directory-tree scratch :validate t)))
