(in-package #:generix-handbook)

(defun run-names-tests ()
  "Check the monitor's registry, launcher labels and process presentation offline."
  (let* ((name 'generix.process-inspector:process-inspector)
         (opener 'generix.process-inspector:open-process-inspector)
         (app (generix.protocol:find-application name))
         (cmd (generix.protocol:find-command opener))
         (row (generix.palette::native-launch-item app nil)))
    (assert (equal '("Activity Monitor" :dev)
                   (list (generix.protocol:application-title app)
                         (generix.protocol:application-default-activity app))))
    (assert (null (generix.protocol:find-command name)))
    (assert (eq opener (generix.protocol:command-name cmd)))
    (assert (null (generix.protocol:find-command (copy-symbol opener))))
    (assert (eq app (generix.palette::palette-item-object row)))
    (assert (equal "Activity Monitor" (generix.palette::palette-item-label row)))
    (assert (search "OPEN-PROCESS-INSPECTOR" (generix.palette::palette-item-detail row)
                    :test #'char-equal))
    (assert (equal "open-process-inspector"
                   (generix.palette::palette-item-label
                    (find cmd (generix.palette::%command-items)
                          :key #'generix.palette::palette-item-object)))))
  ;; Same name, same PID, distinguishable snapshots in the Object Inspector.
  (let ((pane (make-instance 'generix.apps::item-list)))
    (dolist (tick '(111 222))
      (generix.protocol:inspect-object
       (make-instance 'generix.process-inspector:os-process
                      :pid 41 :name "sample" :state "S" :uid 1000 :rss 4096 :start tick :cpu nil)
       pane)
      (let ((rows (generix.apps::list-model pane)))
        (assert (equal "sample [41]" (first rows)))
        (assert (member (format nil "Started at tick ~D after boot" tick) rows :test #'equal)))))
  t)
