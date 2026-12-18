;;;; Keep the experiments in the book tied to the real window manager.
;;;; Loaded only for a desktop export, after the Generix system is available.
(in-package #:generix-handbook)

(defun tile-frames (lesson)
  (multiple-value-bind (width height gap)
      (ecase lesson (:windows (values 1000 700 0)) (:dividing (values 1236 836 12)))
    (let* ((generix.tier1:*window-mapped-hook* nil)
           (generix.tier1:*litho-min-window-gap* 0)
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
               (snap (label &optional clue)
                 (let* ((visible (generix.tier1:engine-list-active-surfaces engine))
                        (focus (find (generix.tier1:engine-focused-surface-id engine) visible
                                     :key #'generix.tier1:surface-entry-id)))
                   (push (list :step label :clue clue :activity (generix.tier1:engine-active-activity engine)
                               :width width :height height :focus (cdr (assoc focus names))
                               :tiles (map 'vector #'record-tile visible))
                         frames)))
               (open-tile (label title)
                 ;; OPEN-SESSION-TOOL focuses the tile after registration.
                 (let ((id (generix.tier1:surface-entry-id
                            (register (generix.tier1:engine-register-native-window engine title) label))))
                   (setf (generix.tier1:engine-focused-surface-id engine) id))))
        (unwind-protect
             (progn
               (generix.tier1::%upsert-output engine 1 0 0 width height 65536)
               (setf (generix.tier1:engine-output-id engine) 1
                     (generix.tier1:engine-output-width engine) width
                     (generix.tier1:engine-output-height engine) height)
               (generix.tier1:engine-set-window-gap engine gap)
               (ecase lesson
                 (:windows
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
                    (snap "Go to WEB")))
                 (:dividing
                  (generix.tier1:engine-set-layout-mode engine :bsp)
                  (let* ((a (open-tile "A" "Settings & Keybinds"))
                         (b (open-tile "B" "Object Inspector"))
                         (c (open-tile "C" "Presentation Listener")))
                    (snap "1 · Stack" "C has focus. Which window will grow if you increase the split?")
                    (dotimes (i 2) (generix.tier1:engine-bsp-resize-split engine 0.05f0))
                    (snap "2 · Grow twice" "The upper tile gets the larger share. Focus stays on the Listener.")
                    (generix.tier1:engine-bsp-move-window engine :left)
                    (snap "3 · Move left" "Look along the Listener’s right edge. Which tile shares more of that edge?")
                    (generix.tier1:engine-bsp-move-window engine :right)
                    (snap "4 · Move right" "The gaps tie. B shared 480 units and A shared 320. C trades places with B.")
                    (generix.tier1:engine-bsp-swap-windows engine c b)
                    (snap "5 · Drag C to B" "C is tall again. Aim for the smaller tile on the right this time.")
                    (generix.tier1:engine-bsp-swap-windows engine c a)
                    (snap "6 · Drag C to A" "Compare with step 2. Both the positions and the unequal cut are back."))))
               (coerce (nreverse frames) 'vector))
          (generix.tier1:destroy-tier1-engine engine))))))
