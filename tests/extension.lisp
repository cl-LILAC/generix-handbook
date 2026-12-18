(in-package #:generix-handbook)

(load (at-root "examples/inspect-slimes.lisp"))

(defun run-extension-tests ()
  "Exercise the reviewed drawer code against a mock in an isolated Generix process."
  (let* ((generix.gbc-studio:*gbc-studios* nil)
         (generix.gbc-studio:*active-gbc-studio* nil)
         (machine (generix.gbc-studio:make-mock-gbc-machine :title "SLIMEARENA")))
    (labels ((region (name)
               (generix.gbc-studio:gbc-read-region
                machine name 0 (generix.gbc-studio:gbc-region-size machine name)))
             (state ()
               (list (generix.gbc-studio:gbc-running-p machine)
                     (generix.gbc-studio:cpu-frame-count
                      (generix.gbc-studio:gbc-snapshot-cpu machine))
                     (mapcar #'region '(:oam :wram :vram :obp :bgp :rom))))
             (sample (pane)
               ;; Invoke the real zero-argument callback without playing a click sound.
               (let ((children (generix.ui:ui-children pane)))
                 (funcall (generix.ui::button-on-click (first children)))
                 (mapcar #'generix.ui:ui-label-text (rest children)))))
      (assert (null (generix.workbench:find-workbench-drawer :handbook-slimes)))
      (unwind-protect
           (let* ((descriptor (handbook.slimes:install))
                  (builder (generix.workbench::extension-body-builder descriptor))
                  (pane (funcall builder nil))
                  (other (funcall builder nil)))
             (assert (eq descriptor (generix.workbench:find-workbench-drawer :handbook-slimes)))
             (assert (and (null (generix.ui:ui-parent pane)) (not (eq pane other))))
             (assert (equal (sample pane) '("Open CHROMA Studio" "" "" "")))
             (make-instance 'generix.gbc-studio:gbc-studio-app :machine machine)
             ;; Four Y, X, tile, flags records, starting at slot 1. P1 plus X flip,
             ;; P3, a hidden sprite, then a stray tile in a slime slot.
             (generix.gbc-studio:gbc-write-region
              machine :oam 4 #(48 72 2 #x21 64 104 2 3 0 56 2 1 104 120 7 1))
             (generix.gbc-studio:gbc-step-frames machine 5)
             (setf (generix.gbc-studio:gbc-running-p machine) t)
             (let ((before (state)))
               (assert (equal (sample pane)
                              '("#1  x 64  y 32  P1" "#2  x 96  y 48  P3"
                                "#3 offscreen" "#4 tile 7?")))
               (assert (equalp before (state))))
             (assert (every (lambda (label) (equal "" (generix.ui:ui-label-text label)))
                            (rest (generix.ui:ui-children other))))
             (assert (equal "#2 missing" (handbook.slimes::slot-line 2 nil)))
             (setf (generix.gbc-studio:gbc-rom-title machine) "OTHER")
             (assert (equal (sample pane) '("Load Slime Arena" "" "" "")))
             (generix.gbc-studio:gbc-close machine)
             (assert (equal (sample pane) '("Machine closed" "" "" ""))))
        (handbook.slimes:uninstall)
        (when (generix.gbc-studio:gbc-open-p machine)
          (generix.gbc-studio:gbc-close machine)))
      (assert (null (generix.workbench:find-workbench-drawer :handbook-slimes)))
      (format t "~&[PASS] Slime drawer reads one frame, isolates views and clears stale rows.~%")
      t)))
