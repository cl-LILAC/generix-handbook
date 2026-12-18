;;;; The diagram is a recording of a real engine. No tiling policy lives in JS.
;;;; Loaded only by a desktop export after the Generix system is available.
(in-package #:generix-handbook)

(defun tile-frames ()
  (let* ((generix.tier1:*window-mapped-hook* nil)
         (generix.sound:*sound-player-command* nil)
         (engine (generix.tier1:make-tier1-engine
                  (generix.fb-backend:make-lisp-framebuffer-backend)))
         (frames nil)
         (names nil))
    (labels ((register (entry label) (push (cons entry label) names) entry)
             (record-tile (e)
               (list :name (or (cdr (assoc e names)) (error "Unexpected tile ~s" e))
                     :rect (vector (generix.tier1:surface-entry-x e)
                                   (generix.tier1:surface-entry-y e)
                                   (generix.tier1:surface-entry-width e)
                                   (generix.tier1:surface-entry-height e))))
             (snap (label)
               (let* ((visible (generix.tier1:engine-list-active-surfaces engine))
                      (focus (find (generix.tier1:engine-focused-surface-id engine) visible
                                   :key #'generix.tier1:surface-entry-id)))
                 (push (list :step label :activity (generix.tier1:engine-active-activity engine)
                             :focus (cdr (assoc focus names))
                             :tiles (map 'vector #'record-tile visible))
                       frames))))
      (unwind-protect
           (progn
             (generix.tier1::%upsert-output engine 1 0 0 1000 700 65536)
             (setf (generix.tier1:engine-output-id engine) 1
                   (generix.tier1:engine-output-width engine) 1000
                   (generix.tier1:engine-output-height engine) 700)
             (generix.tier1:engine-set-window-gap engine 0)
             (register (generix.tier1:engine-register-native-window engine "A") "A")
             (register (generix.tier1::%register-surface engine 23 320 240 "sample" "B") "B")
             (generix.tier1:engine-focus-next engine)
             (snap "Focus A")
             (let ((c (register (generix.tier1:engine-register-native-window engine "C") "C")))
               (snap "Register C")
               (generix.tier1:engine-focus-next engine)
               (snap "Next")
               (generix.tier1:engine-focus-next engine)
               (snap "Next again")
               (generix.tier1:engine-bsp-toggle-split-axis engine)
               (snap "Flip split")
               (generix.tier1:engine-move-surface-to-activity
                engine (generix.tier1:surface-entry-id c) :web)
               (snap "Send C to WEB")
               (generix.tier1:engine-set-activity engine :web)
               (snap "Go to WEB"))
             (coerce (nreverse frames) 'vector))
        (generix.tier1:destroy-tier1-engine engine)))))
