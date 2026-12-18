(in-package #:generix-handbook)

(defun check-desk-panel-order ()
  ;; Give the real ordering functions private settings, caches and panel list.
  ;; Read the existing definitions, never register widgets or poll a device.
  (let ((generix.protocol::*settings* (make-hash-table))
        (generix.protocol:*setting-change-hook* nil)
        (generix.front-panel::*bar-panels* (make-hash-table))
        (generix.front-panel::*bar-layout* nil)
        (generix.front-panel::*bar-revision* 0)
        (generix.bar-widgets::*resolved-revision* -1)
        (generix.bar-widgets::*front-items* nil)
        (generix.bar-widgets::*top-items* nil))
    (dolist (key '(:front-panel-widgets :top-bar-widgets))
      (generix.protocol::%register-setting
       key 'simple-vector (if (eq key :front-panel-widgets)
                              (copy-seq generix.bar-widgets::*default-front*) #())
       "Test order" nil)
      (generix.protocol:register-setting-observer key 'generix.bar-widgets::layout-changed))
    (flet ((ids ()
             (mapcar #'generix.bar-widgets:bar-widget-id
                     (generix.bar-widgets:list-bar-widgets :front-panel))))
      (let ((start (ids)))
        (assert (equal '(:menu-button :workbench :apps-drawer :activities)
                       (subseq start 0 4)))
        (assert (member :hook-breaker start))
        (assert (member :clock start))
        (assert (not (member :clock-display start)))
        (generix.bar-widgets:move-bar-widget :front-panel :apps-drawer 1)
        (assert (equal '(:activities :apps-drawer) (subseq (ids) 2 4)))
        (generix.bar-widgets:move-bar-widget :front-panel :apps-drawer -1)
        (assert (equal start (ids)))
        ;; Undoing a move restores the displayed order, yet the saved spec
        ;; now names the resolved instruments as well as the expansion point.
        (let ((spec (generix.protocol:setting-value :front-panel-widgets)))
          (assert (find :legacy-items spec))
          (assert (find :hook-breaker spec)))
        (generix.bar-widgets:toggle-bar-widget :front-panel :apps-drawer)
        (assert (not (member :apps-drawer (ids))))
        (generix.bar-widgets:toggle-bar-widget :front-panel :apps-drawer)
        (assert (eq :apps-drawer (car (last (ids)))))))))

(defun check-desk-panel-breaker ()
  ;; A private hook with no observer can fail and recover without involving
  ;; the compositor, reporting an incident or changing the running layout.
  (let ((generix.isolation:*fault-observer* nil)
        (hook (generix.isolation:make-guarded-hook :test #'+)))
    (generix.isolation:update-guarded-hook
     hook (lambda (a b) (declare (ignore a b)) (error "Fixture fault")))
    (assert (= 5 (generix.isolation:invoke-guarded-hook-2 hook 2 3)))
    (assert (generix.isolation:guarded-hook-tripped-p hook))
    (assert (search "Fixture fault" (generix.isolation:guarded-hook-last-condition-message hook)))
    (generix.isolation:reset-guarded-hook hook)
    (assert (not (generix.isolation:guarded-hook-tripped-p hook)))
    (assert (equal "" (generix.isolation:guarded-hook-last-condition-message hook)))
    (assert (= 1 (generix.isolation:guarded-hook-fault-count hook)))))

(defun run-desk-panel-tests ()
  "Exercise the Handbook's panel examples in memory."
  (check-desk-panel-order)
  (check-desk-panel-breaker)
  t)
