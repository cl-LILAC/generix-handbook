;;;; Two offscreen Studio apps, two games, one physical palette control.
;;;; Run in a private process with sbcl --script examples/two-windows.lisp
(load (merge-pathnames "load-studio.lisp" *load-truename*))
(let ((*compile-verbose* nil)) (asdf:load-system "generix/chroma" :verbose nil))

(defpackage #:handbook.two-windows
  (:use #:cl)
  (:local-nicknames (#:g #:generix.gbc-studio)
                    (#:c #:generix.chroma)
                    (#:ui #:generix.ui)))
(in-package #:handbook.two-windows)

(defun bg-colors (program)
  (let ((asset (find-if (lambda (p) (and (eq :bg (c:palette-asset-kind p))
                                         (zerop (c:palette-asset-index p))))
                        (c:program-palettes program))))
    (copy-seq (c:palette-asset-colors-rgb555 asset))))

(defun region (machine key)
  (copy-seq (g:gbc-read-region machine key 0 (g:gbc-region-size machine key))))

(defun wait-for-palette (machine program)
  ;; Boot images vary. Wait until the game has loaded its own background palette.
  (let ((colors (bg-colors program)))
    (loop repeat 480
          do (g:gbc-step-frame machine)
          when (let ((bytes (g:gbc-read-region machine :bgp 0 8)))
                 (loop for i from 0 below 4 for offset = (* i 2)
                       always (= (aref colors i)
                                 (+ (aref bytes offset) (ash (aref bytes (1+ offset)) 8)))))
            return t
          finally (error "No background palette for ~A." (c:program-name program)))))

(defun observe (machine program)
  ;; Copy the bytes now. Holding two references to the same array hides mutations.
  (list (region machine :bgp) (bg-colors program)
        (region machine :rom) (copy-seq (c:program-rom-octets program))))

(defun report (name before after)
  (destructuring-bind (ram asset machine-rom builder-rom) before
    (destructuring-bind (new-ram new-asset new-machine-rom new-builder-rom) after
      (format t "~&~A  RAM ~:[same~;changed~]  asset ~:[same~;changed~] (~D -> ~D)  ROMs ~:[changed~;same~]~%"
              name (not (equalp ram new-ram)) (not (equalp asset new-asset))
              (length asset) (length new-asset)
              (and (equalp machine-rom new-machine-rom) (equalp builder-rom new-builder-rom)))
      (assert (and (equalp machine-rom new-machine-rom) (equalp builder-rom new-builder-rom)))
      (assert (if (eq name :a) (not (equalp ram new-ram)) (equalp ram new-ram)))
      (and (not (equalp asset new-asset)) (length new-asset)))))

(defun press-red (app)
  (let ((editor (ui:ui-widget app :make-pal-view)))
    (assert (eq (g:studio-machine app) (c::palette-editor-machine editor)))
    (assert (and (eq :bg (c::palette-editor-kind editor))
                 (zerop (c::palette-editor-index editor))))
    (ui:ui-layout (ui:ui-app-root app) 0 0 1280 746)
    ;; Send a press near the red end of R5, choosing the opposite end if necessary.
    (multiple-value-bind (x y width) (c::%palette-bar-rect editor 0)
      (let* ((index (c::palette-editor-selected-swatch editor))
             (word (aref (c::palette-editor-colors editor) index))
             (dx (if (= 31 (logand word 31)) 1 (1- width))))
        (assert (ui:ui-handle-pointer editor :press
                 (+ (ui:ui-x editor) x dx) (+ (ui:ui-y editor) y 4) 272 0))))))

(defun experiment (backend target)
  (let ((g:*active-gbc-studio* nil) (g:*gbc-studios* nil)
        (c:*active-chroma-program* nil)
        (a (g:make-gbc-machine :backend backend)) (b nil))
    (unwind-protect
         (let* ((window-a (make-instance 'g:gbc-studio-app :machine a))
                (pa (c:chroma-compile-and-load 'c:chroma-slime-arena :machine a :studio window-a)))
           (when (eq backend :sameboy) (wait-for-palette a pa))
           (g:gbc-studio-open-palette-in-pal window-a (first (g:gbc-palettes a)))
           (setf b (g:make-gbc-machine :backend backend))
           (let* ((window-b (make-instance 'g:gbc-studio-app :machine b))
                  (pb (c:chroma-compile-and-load 'c:chroma-quest :machine b :studio window-b)))
             (when (eq backend :sameboy) (wait-for-palette b pb))
             (assert (eq pb c:*active-chroma-program*))
             (let ((before-a (observe a pa)) (before-b (observe b pb))
                   (c:*active-chroma-program* (ecase target (:a pa) (:b pb) (:none nil))))
               (format t "~&~%~A, editor A, current program ~A~%"
                       backend target)
               (press-red window-a)
               (let* ((change-a (report :a before-a (observe a pa)))
                      (change-b (report :b before-b (observe b pb))))
                 ;; These are observations about a revision, never desired invariants.
                 (unless (ecase target
                           (:a (and (eql 4 change-a) (not change-b)))
                           (:b (and (not change-a) (eql 4 change-b)))
                           (:none (assert (not (or change-a change-b))) t))
                   (warn "Asset behavior changed. Recheck the evidence in studio-design."))))))
      (when b (g:gbc-close b))
      (g:gbc-close a))))

(dolist (backend (if (g:sameboy-available-p) '(:mock :sameboy) '(:mock)))
  (dolist (target '(:b :a :none))
    (experiment backend target)))
