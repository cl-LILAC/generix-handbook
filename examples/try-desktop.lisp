;;;; Run with make try-desktop. This example uses Generix's own session loop.
(require :asdf)
(unless (and (uiop:getenvp "HANDBOOK_PROFILE")
             (equal (uiop:getenvp "HANDBOOK_PROFILE") (uiop:getenv "HOME"))
             (equal (uiop:getenv "WLR_BACKENDS") "wayland"))
  (error "Use make try-desktop to set up a temporary profile."))

(defun source-path (key file)
  (merge-pathnames file (uiop:getenv-absolute-directory key)))

(let ((*compile-verbose* nil) (*load-verbose* nil))
  (asdf:load-asd (source-path "CL_SIDE2_DIR" "cl-side2.asd"))
  (asdf:load-asd (source-path "GENERIX_DIR" "generix.asd"))
  (asdf:load-system :generix :verbose nil))

;; Check the actual destination before allowing the Settings exercise.
(assert (equal (merge-pathnames ".config/generix/settings.lisp" (user-homedir-pathname))
               (generix.settings:settings-default-config-path)))
(generix.canvas:ensure-fonts-loaded (source-path "GENERIX_DIR" "build/libgenerix_font.so"))
(let* ((generix.sound:*sound-player-command* nil)
       (generix.session::*session-power-backend-fn*
         (lambda (action)
           (declare (ignore action))
           (values nil "Power actions are disabled in this exercise.")))
       (generix.settings:*auto-save-config-p* t)
       (session (generix.session:make-workspace-session
                 :library (source-path "GENERIX_DIR" "build/libhal_wlroots.so")
                 :nested-p t :headless-p nil :width 1280 :height 720
                 :launch-listener-p t :launch-inspector-p nil)))
  (unwind-protect
       (progn
         (format t "~&Try the clock. To leave, use Super+Escape then Return.~%")
         (finish-output)
         ;; Here the only output is the outer window. Closing it ends
         ;; this exercise even if the inner desktop has no quit request.
         (loop with engine = (generix.session:session-engine session)
               while (and (generix.session:session-running-p session)
                          (generix.tier1:engine-output-ready-p engine))
               do (generix.session:session-step-guarded session :timeout-ms 150)))
    (generix.session:destroy-desktop-session session)))
