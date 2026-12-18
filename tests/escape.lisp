(in-package #:generix-handbook)

;; Keep this fixture wholly inside Lisp. No compositor, device or native shim.
(defclass escape-input-sink ()
  ((flags :initform nil :accessor escape-flags)))

(defmethod generix.hal:backend-set-input-grab ((sink escape-input-sink) flags)
  (setf (escape-flags sink) flags))

(defun run-escape-tests ()
  "Test the focus toggle, Meta-Run exception list and quit overlay input."
  (let* ((sink (make-instance 'escape-input-sink))
         (entry (generix.tier1::make-surface-entry :id 17 :kind :native :active-p t))
         (engine (generix.tier1::%make-tier1-engine
                  :backend sink :focused-surface-id 17 :surface-count 1
                  :surfaces (vector entry)
                  :layout-hook (generix.isolation:make-guarded-hook :layout-frame #'identity)))
         (session (make-instance 'generix.session:desktop-session
                                 :engine engine :workspace-mode :workspace :running-p t))
         (generix.session:*active-session* session)
         (generix.palette::*meta-run-window* nil))
    (assert (eq (generix.protocol:lookup-key :global-wm #x40 #x66)
                'generix.session::toggle-fullscreen))
    (assert (not (generix.session::%meta-run-allowed-global-chord-p #x66 #x40)))
    (assert (generix.session::%meta-run-allowed-global-chord-p #xff1b #x40))
    (generix.session::toggle-fullscreen nil)
    (assert (= 17 (generix.tier1::engine-fullscreen-surface-id engine)))
    (generix.session::toggle-fullscreen nil)
    (assert (zerop (generix.tier1::engine-fullscreen-surface-id engine)))
    (assert (= 17 (generix.tier1::engine-focused-surface-id engine)))
    ;; Enter the state following the prompt paint. Do not draw anything.
    (flet ((prompt ()
             (setf (generix.session::quit-confirmation-p session) t
                   (generix.session:session-running-p session) t)
             (generix.session::sync-input-grab session)
             (assert (plusp (escape-flags sink))))
           (press (keysym mods)
             (generix.session::%handle-session-input
              session :key 0 keysym mods generix.hal:+hal-key-pressed+)))
      (prompt)
      (press #xff1b 0)
      (assert (and (generix.session:session-running-p session)
                   (not (generix.session::quit-confirmation-p session))
                   (zerop (escape-flags sink))))
      (prompt)
      (press #xff1b #x40)
      (assert (not (generix.session:session-running-p session)))
      (prompt)
      (press #xff0d 0)
      (assert (not (generix.session:session-running-p session)))))
  (format t "~&[PASS] Focused full screen, Meta-Run exceptions, plain Escape and quit confirmation.~%")
  t)
