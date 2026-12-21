;;;; Offline Handbook cases for CLI parsing, permissions, recovery, log paging
;;;; and service restart budgets. Run from the Handbook root with trusted sources:
;;;;   sbcl --noinform --no-sysinit --no-userinit --script tests/system-offline.lisp
;;;; LILAC_OS_DIR and LILAC_INIT_DIR override the two sibling repositories.
;;;; No CLI entry point, supervisor loop, daemon socket or child service.
(require :asdf)
(defparameter *system-book-os*
  (uiop:ensure-directory-pathname (or (uiop:getenvp "LILAC_OS_DIR") "../lilac-os/")))
(defparameter *system-book-init*
  (uiop:ensure-directory-pathname (or (uiop:getenvp "LILAC_INIT_DIR") "../lilac-init/")))
(let ((*compile-verbose* nil) (*load-verbose* nil))
  (dolist (file (list (merge-pathnames "cl-lblm.asd" *system-book-os*)
                      (merge-pathnames "cl-init.asd" *system-book-init*)))
    (asdf:load-asd (truename file)))
  (asdf:load-system :cl-lblm)
  (asdf:load-system :cl-init))

(in-package #:cl-lblm)

;; Evaluate policy only. No hardware, notifications or live sleep.
(assert (equal '(:ignore :mem :ignore)
               (loop for source in '(t nil :unknown)
                     collect (power-policy-action '(:lid-ac :ignore :lid-battery :mem)
                                                  :lid-close source))))
(dolist (target '("mem" "ignore"))
  (assert (eq :power (getf (parse-ctl-args (list "power" "policy" "set" "lid-battery" target))
                            :command))))
(format t "~&[PASS] Lid policy and undo parsed without sending a power event.~%")

;; Inspect both shipped service commands without activating any swap.
(dolist (profile '(("hardware/mkosi.extra" nil) ("reform" (:mount-local))))
  (let* ((path (format nil "image/~A/etc/lilac/services.lisp" (first profile)))
         (services (cl-init::%parse-manifest-file (merge-pathnames path cl-user::*system-book-os*)))
         (swap (find :lilac-local-swap services :key (lambda (row) (getf row :name)))))
    (assert (and (getf swap :autostart) (eq (getf swap :restart-policy) :never)))
    (assert (equal (getf swap :dependencies) (second profile)))
    (assert (equal (getf swap :command) '("/usr/local/bin/lilac-ctl" "swap" "activate")))
    (assert (eq :activate (getf (parse-ctl-args (rest (getf swap :command))) :subcommand)))))
(assert (eq :error (getf (parse-ctl-args '("--user" "swap" "enable")) :command)))
(format t "~&[PASS] Both hardware manifests apply the existing swap choice once.~%")

;; The two names in a save request need not name the same generation.
(let* ((options (parse-ctl-args '("world" "save" "--base" "gen-010" "--id" "gen-011")))
       (status '(:running "gen-009")))
  (assert (eq :save (getf options :subcommand)))
  (assert (equal "gen-011" (getf options :id)))
  (assert (equal "gen-010" (%world-base status (getf options :base))))
  (assert (equal "gen-009" (%world-base status))))
(dolist (args '(("world" "discard") ("world" "publish" "gen-011")))
  (assert (eq :error (getf (parse-ctl-args args) :command))))
(dolist (pair '(("logs" :recent-logs (:limit 50)) ("list" :list-services nil)
                ("generations" :list-generations nil)))
  (let ((request (cl-init::%shortcut->control-request (first pair))))
    (assert (eq (second pair) (getf request :op)))
    (assert (equal (third pair) (getf request :args)))))
(format t "~&[PASS] World save and supervisor shortcuts parsed without dispatch.~%")

(let* ((args (parse-ctl-args '("--user" "--init-sock" "/example/user.sock" "--sexp"
                              "service" "inspect" "wireplumber")))
       (logs (parse-ctl-args '("logs" "--level" "warn" "--contains" "lock")))
       (global (parse-ctl-args '("services")))
       (personal (parse-ctl-args '("--user" "services"))))
  (assert (equal "/example/user.sock" (getf args :init-sock)))
  (assert (and (getf args :sexp) (eq :service (getf args :command))
               (eq :inspect (getf args :subcommand)) (eq :wireplumber (getf args :name))))
  (assert (and (eq :warn (getf logs :level)) (equal "lock" (getf logs :contains))))
  (assert (equal (getf personal :logd-sock) (getf global :logd-sock)))
  (assert (equal (getf personal :hostd-sock) (getf global :hostd-sock)))
  (assert (eq :error (getf (parse-ctl-args '("services" "--user")) :command))))

(assert (eq :error (getf (parse-ctl-args '("--socket" "/example/init.sock" "list")) :command)))

;; Check the argument vectors with the real parsers, without dispatching them.
(dolist (case '((:services "services") (:faults "faults") (:gen "gen" "list" "desktop")))
  (let ((options (parse-ctl-args (append '("--init-sock" "/example/init.sock" "--sexp") (cdr case)))))
    (assert (equal "/example/init.sock" (getf options :init-sock)))
    (assert (and (getf options :sexp) (eq (car case) (getf options :command))))
    (when (eq :gen (car case))
      (assert (and (eq :list (getf options :subcommand)) (eq :desktop (getf options :slot)))))))

(let* ((file "/example/registries.sexp")
       (sha (make-string 64 :initial-element #\a))
       (opts (list "--registries-config" file "--channel" "desktop/x86_64"))
       (reg (append '("--registry" "sample") opts))
       (id '("--id" "gen-011"))
       (remote (parse-ctl-args (append '("--sexp" "gen" "remote-list" "desktop") reg '("--arch" "x86_64"))))
       (plan (parse-ctl-args (append '("--sexp" "gen" "pull" "desktop") reg id '("--plan"))))
       (pull (parse-ctl-args (append '("--sexp" "world" "pull") reg id (list "--sha256" sha))))
       (publish (parse-ctl-args (append '("--sexp" "world" "publish" "gen-011") reg '("--no-latest"))))
       (build (parse-build-cli-args
               (append '("desktop" "--generix-dir" "/example/generix" "--lilac-os-dir" "/example/os")
                       id '("--push" "sample") opts '("--no-latest" "--sexp")))))
  (dolist (command (list remote plan pull publish build))
    (assert (and (equal file (getf command :registries-config))
                 (equal "desktop/x86_64" (getf command :channel)))))
  (assert (eq :remote-list (getf remote :subcommand)))
  (assert (getf plan :plan-only))
  (assert (equal sha (getf pull :sha256)))
  (assert (getf publish :no-latest))
  (assert (and (eq :desktop (getf build :mode)) (equal "sample" (getf build :push-target))
               (not (getf build :set-latest t)))))


(let ((rules (load-hostd-policy :path (merge-pathnames "image/hardware/mkosi.extra/etc/lilac/policy.sexp"
                                                          cl-user::*system-book-os*)))
      (seat '(:uid 1700 :groups ("seat")))
      (wheel '(:uid 1701 :groups ("wheel"))))
  (assert (eq :allow (evaluate-policy rules seat :world-status)))
  (assert (eq :allow (evaluate-policy rules seat :os-list)))
  (assert (eq :deny (evaluate-policy rules seat :os-rollback)))
  (assert (eq :auth-required (evaluate-policy rules wheel :os-rollback))))

(let* ((ledger (list :active "gen-011" :trial "gen-011" :known-good "gen-010"))
       (snap (make-instance 'os-snapshot :id "os-004" :subvol "@snapshots/os-004"
                            :metadata '(:restore-id "local" :restore-subvol "@restore-points/os-004"))))
  ;; GETF can extend a sparse plist at the front. %READ-STATE normally
  ;; supplies those missing keys. Capture the full returned ledger here.
  (setf ledger (%world-promote ledger "gen-011"))
  (assert (and (equal (getf ledger :previous-good) "gen-010")
               (equal (getf ledger :known-good) "gen-011")
               (null (getf ledger :trial))))
  (flet ((match (tag &optional (points (list snap)))
           (%world-restore-point (list :os-snapshot "os-004" :os-restore-id tag) points)))
    (assert (eq :matched (match "local")))
    (assert (eq :different (match "elsewhere")))
    (assert (eq :missing (match "local" nil)))
    (assert (eq :untracked (match nil)))))

;; Exercise syntax and selection only. These invented indexes carry no signature.
(flet ((entry (id digit created)
         (let ((sha (make-string 64 :initial-element digit)))
           (list :id id :created-at created :sha256 sha :size-bytes 5000
                 :blob (format nil "blobs/~A.tar.zst" sha))))
       (catalog (time latest entries)
         (validate-registry-index
          (list :version 1 :registry "sample" :updated-at time
                :channels (list (list :name "desktop/x86_64" :slot :desktop
                                      :arch :x86_64 :latest latest :entries entries))))))
  (let* ((a (entry "gen-011" #\a 10))
         (b (entry "gen-012" #\b 20))
         (new (registry-index-find-channel (catalog 21 "gen-012" (list a b)) "desktop/x86_64"))
         (old (registry-index-find-channel (catalog 11 "gen-011" (list a)) "desktop/x86_64")))
    (assert (equal "gen-012" (getf (registry-index-find-entry new) :id)))
    (assert (equal "gen-011" (getf (registry-index-find-entry old) :id)))
    (assert (equal (getf a :sha256) (getf (registry-index-find-entry new "gen-011") :sha256)))
    (assert (handler-case (progn (catalog 21 "gen-011" (list a a)) nil)
              (registry-error () t)))))
(format t "~&[PASS] Herbarium schema, latest pointer and explicit generation lookup.~%")

;; The store assigns real sequence numbers. Make a burst longer than one tail page.
(ensure-directories-exist "build/")
(let* ((dir (uiop:ensure-directory-pathname
             (sb-posix:mkdtemp (namestring (merge-pathnames "build/system-XXXXXX" (truename "."))))))
       (store (make-log-store :dir (namestring dir))))
  (unwind-protect
       (progn
         (append-log-entry store :level :warn :source :cl-init :subsystem :service
                           :message "Scheduling restart 3/3 for :SYNCTHING")
         (append-log-entry store :level :error :source :service-event :subsystem :syncthing
                           :message "service-fault" :data '(:exit-code 2))
         (assert (= 2 (length (query-log-store store :min-level :warn))))
         (assert (= 1 (length (query-log-store store :contains "syncthing"))))
         (let ((cursor (getf (first (query-log-store store :limit 1)) :seq)))
           (dotimes (i 205)
             (append-log-entry store :message (format nil "sample ~D" i)))
           (let ((batch (query-log-store store :after-seq cursor :limit 200)))
             (assert (= 200 (length batch)))
             (assert (= (+ cursor 6) (getf (first batch) :seq)))
             (assert (= (+ cursor 205) (getf (car (last batch)) :seq))))))
    (close-log-store store)
    (uiop:delete-directory-tree dir :validate t)))

(in-package #:cl-init)

;; The provider's two attempts and Epoch's explicit single attempt both
;; use the initrd decision. No real subvolumes or boots are involved.
(dolist (budget '(1 2))
  (let ((state (list :active "os-005" :known-good "os-004" :trial "os-005" :max-trial-boots budget))
        (descriptors '((:id "os-005" :subvol "@snapshots/os-005")
                       (:id "os-004" :subvol "@snapshots/os-004"))))
    (dolist (expected (append (make-list budget :initial-element "os-005") '("os-004")))
      (multiple-value-bind (choice subvol next event)
          (resolve-os-generation-boot state descriptors
                                      :available-subvols '("@snapshots/os-004" "@snapshots/os-005"))
        (declare (ignore subvol event))
        (assert (equal expected choice))
        (setf state next)))
    (assert (equal '("os-005") (getf state :unhealthy)))
    (assert (null (getf state :trial)))))

;; Use only data transitions. In particular, never run START-SERVICE or poll the due retries.
(let* ((*services* (make-hash-table :test #'eq))
       (*log-ring* (make-log-ring))
       (*console-log-stream* nil)
       (*log-event-hook* nil)
       (sup (make-supervisor :reap-orphans-p nil))
       (svc (first (load-service-manifest-string
                    "(:name :syncthing :command (\"/example/never-run\") :autostart nil
                      :max-restarts 3 :backoff-seconds 0.5 :restart-policy :on-failure)"))))
  (assert (null (service-generation-slot svc)))
  (dotimes (i 4)
    (%record-service-failure sup svc :exit-nonzero "exited with code 2" 2)
    (if (< i 3)
        (progn
          (assert (eq :backoff (service-state svc)))
          (assert (= (1+ i) (service-restart-count svc)))
          (assert (null (list-pending-faults sup))))
        (assert (eq :failed (service-state svc)))))
  (assert (= 1 (length (list-pending-faults sup))))
  (assert (equal '(0.5 1.0 2.0)
                 (loop for record in (recent-logs :limit 50)
                       for delay = (getf (getf (log-record->plist record) :data) :delay)
                       when delay collect delay)))
  (resolve-pending-fault sup 1 :mark-failed)
  (assert (and (eq :failed (service-state svc)) (null (list-pending-faults sup)))))
(format t "~&[PASS] Offline CLI, policy, generation and OS identity, log paging and supervisor failures.~%")

(in-package #:cl-lblm)
;; Parse the new manual's examples. Never run the host or package client.
(let ((pull (parse-ctl-args '("pkg" "pull" "calendar" "--version" "1.2.3")))
      (trial (parse-ctl-args '("world" "pull" "--id" "gen-012" "--trial"))))
  (assert (and (eq :pull (getf pull :subcommand))
               (equal "1.2.3" (getf pull :version)) (null (getf pull :activate))))
  (assert (and (eq :world (getf trial :command)) (getf trial :trial)))
  (dolist (args '(("power" "inhibitors") ("--user" "power" "inhibitors")))
    (assert (eq :power (getf (parse-ctl-args args) :command)))))
