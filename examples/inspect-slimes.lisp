;;;; Load in Generix, then call INSTALL or UNINSTALL on the desktop thread.
(defpackage #:handbook.slimes
  (:use #:cl)
  (:local-nicknames (#:gbc #:generix.gbc-studio)
                    (#:ui #:generix.ui)
                    (#:wb #:generix.workbench))
  (:export #:install #:uninstall))
(in-package #:handbook.slimes)

(defun slot-line (slot sprites)
  (let ((sp (find slot sprites :key #'gbc:sprite-index)))
    (cond ((null sp) (format nil "#~D missing" slot))
          ((not (gbc:sprite-visible-p sp)) (format nil "#~D offscreen" slot))
          ((/= 2 (gbc:sprite-tile sp))
           (format nil "#~D tile ~D?" slot (gbc:sprite-tile sp)))
          (t (format nil "#~D  x ~D  y ~D  P~D"
                     slot (- (gbc:sprite-x sp) 8) (- (gbc:sprite-y sp) 16)
                     (gbc:sprite-palette-index sp))))))

(defun snapshot (machine)
  (cond ((null machine) '("Open CHROMA Studio"))
        ((not (gbc:gbc-open-p machine)) '("Machine closed"))
        ((not (equal "SLIMEARENA" (gbc:gbc-rom-title machine))) '("Load Slime Arena"))
        (t (let ((sprites (gbc:gbc-oam-entries machine)))
             (loop for slot from 1 to 4 collect (slot-line slot sprites))))))

(defun build-drawer (workbench)
  (declare (ignore workbench))
  (let ((rows (loop repeat 4 collect (ui:ui-lbl "" :font :mono-small))))
    (flet ((sample ()
             (let* ((studio gbc:*active-gbc-studio*)
                    (lines (snapshot (and studio (gbc:studio-machine studio)))))
               (dolist (row rows)
                 (setf (ui:ui-label-text row) (or (pop lines) ""))))))
      (apply #'ui:ui-col :padding 6 :gap 4 (ui:ui-btn "Sample" #'sample) rows))))

(defvar *installed* nil)

(defun install ()
  "Add the Slime drawer to Workbench. Call on the desktop thread."
  (let ((current (wb:find-workbench-drawer :handbook-slimes)))
    (when (and current (not (eq current *installed*)))
      (error "Another drawer owns :handbook-slimes.")))
  (setf *installed*
        (wb:define-workbench-drawer :handbook-slimes :label "Slime" :order 90
          :body-builder #'build-drawer)))

(defun uninstall ()
  "Remove only the drawer installed by this example. Call on the desktop thread."
  (when (and *installed* (eq *installed* (wb:find-workbench-drawer :handbook-slimes)))
    (wb:remove-workbench-drawer :handbook-slimes))
  (setf *installed* nil))
