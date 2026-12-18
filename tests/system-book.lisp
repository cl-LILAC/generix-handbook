(in-package #:generix-handbook)

(defun run-system-book-tests ()
  "Use a private manager, a fresh mock and data records. Never enter the registry or Logs UI."
  (let* ((generix.session:*session-step-pollers* nil)
         (generix.service-manager::*active-service-manager-apps* nil)
         (generix.service-manager::*service-manager-window* nil)
         (generix.sound:*sound-player-command* nil)
         (mock (generix.service-manager:detect-service-backend :prefer :mock))
         (app (make-instance 'generix.service-manager:service-manager-app
                             :backend mock :backend-choice :mock)))
    (unwind-protect
         (progn
           (assert (eq :mock (generix.service-manager:svc-backend-kind mock)))
           (let ((all (generix.service-manager:svc-app-services app)))
             (assert (= 13 (length all)))
             (assert (= 11 (count :running all :key #'generix.service-manager:service-state)
                        ;; Check the three categories add up to the original list.
                        (- (length all) (count :failed all :key #'generix.service-manager:service-state)
                           (count :stopped all :key #'generix.service-manager:service-state)))))
           (generix.service-manager:svc-app-select-filter app :failed)
           (let* ((rows (generix.service-manager:svc-app-filtered-services app))
                  (svc (first rows)))
             (assert (equal '("syncthing") (mapcar #'generix.service-manager:service-name rows)))
             (assert (generix.service-manager:service-enabled-p svc))
             (assert (null (generix.service-manager:service-pid svc)))
             (assert (equal '("iwd") (generix.service-manager:service-dependencies svc)))
             (generix.service-manager:svc-app-select-service app svc)
             (let ((logs (generix.service-manager:svc-app-logs app)))
               (assert (equal '(:info :warn :error :error)
                              (mapcar #'generix.service-manager:log-line-level logs)))
               (assert (search "exit code 2" (generix.service-manager:log-line-message (third logs))))))
           (generix.service-manager:svc-app-select-tab app :faults)
           (let ((fault (first (generix.service-manager:svc-app-faults app))))
             (assert (= 1 (generix.service-manager:fault-id fault)))
             (assert (equal '(:retry-service :disable-service :mark-failed)
                            (generix.service-manager:fault-restarts fault)))
             (assert (generix.service-manager:svc-app-invoke-fault-restart app :mark-failed fault)))
           (assert (null (generix.service-manager:svc-app-faults app)))
           (assert (= 1 (length (generix.service-manager:svc-app-filtered-services app))))
           (assert (search "healthy" (generix.ui:ui-label-text
                                      (generix.service-manager::%w-fault-summary app))))
           ;; A fresh in-memory backend starts with the same unresolved fault.
           (let ((fresh (generix.service-manager:detect-service-backend :prefer :mock)))
             (assert (generix.service-manager:svc-invoke-restart fresh 1 :retry-service))
             (assert (null (generix.service-manager:svc-list-faults fresh)))
             (assert (eq :running (generix.service-manager:service-state
                                   (find "syncthing" (generix.service-manager:svc-list-services fresh)
                                         :test #'equal :key #'generix.service-manager:service-name))))))
      (generix.windows:app-window-closing app nil)))
  ;; The pinned Service Manager still constructs an older fallback dialect.
  (assert (equal '("--socket" "/example/init.sock" "list")
                 (generix.service-manager::%lilac-cli-args-for-op
                  "/example/init.sock" :list-services nil)))
  (let* ((record (generix.workbench::plist->logd-record
                  '(:seq 42 :timestamp 4006125868 :source :service-event
                    :level :error :subsystem :syncthing :message "service-fault"
                    :data (:name :syncthing :exit-code 2))))
         (cells (generix.workbench::%log-row-cells record)))
    (assert (eq record (first cells)))
    (assert (uiop:string-prefix-p "#42 " (second cells)))
    (assert (equal '("ERROR" "service-event/syncthing" "service-fault") (cddr cells)))
    (assert (= 2 (getf (generix.workbench::logd-record-data record) :exit-code))))
  ;; Use the real card action with in-memory replies. Never invoke lilac-ctl.
  (let* ((sha (make-string 64 :initial-element #\a))
         (other (make-string 64 :initial-element #\b))
         (calls nil)
         (channel "desktop/x86_64")
         (row (list :registry "sample" :slot :desktop :channel channel
                    :id "gen-011" :sha256 sha :abi-compatible-p t))
         (registry '(:name "sample")))
    (flet ((simulate (plan-sha installed-sha)
             (setf calls nil)
             (generix.service-manager::herb-pull
              registry channel row (constantly nil)
              (lambda (args)
                (push args calls)
                (let ((plan (copy-list row)))
                  (setf (getf plan :sha256) plan-sha
                        (getf plan :signature) '(:verified t))
                  plan))
              (lambda (args &optional timeout)
                (declare (ignore timeout))
                (push args calls)
                (list :installed t :id "gen-011" :sha256 installed-sha)))))
      (simulate sha sha)
      (assert (equal (reverse calls)
                     (list '("pull" "desktop" "--registry" "sample" "--channel" "desktop/x86_64"
                             "--id" "gen-011" "--activate" "--plan")
                           (list "pull" "--registry" "sample" "--channel" channel
                                 "--id" "gen-011" "--sha256" sha)
                           '("trial" "gen-011"))))
      (assert (handler-case (progn (simulate other sha) nil)
                (error (e) (search "changed plan" (princ-to-string e)))))
      (assert (= 1 (length calls)))
      (assert (handler-case (progn (simulate sha other) nil)
                (error (e) (search "installed world" (princ-to-string e)))))
      (assert (= 2 (length calls)))))
  (format t "~&[PASS] Herbarium card, plan and trial with synthetic replies.~%")
  (format t "~&[PASS] Mock service lifecycle, unresolved failure after acknowledgement, Workbench log row.~%")
  t)
