;;;; A desktop menu extension. Load as a trusted plugin in a practice session.
(defpackage #:handbook.paint-meter
  (:use #:cl #:generix.ui)
  (:local-nicknames (#:menu #:generix.desktop-menu)
                    (#:session #:generix.session)
                    (#:windows #:generix.windows)))
(in-package #:handbook.paint-meter)

(defun make-meter ()
  "Build a fresh readout. Only a button action reads the counters."
  (let* ((app (make-instance 'ui-window-app :title "Paint Meter"))
         (root (ui-app-root app))
         (heading (ui-lbl "No sample yet" :id :heading :font :ui-bold))
         (size (ui-lbl "Content area" :id :size))
         (events (ui-lbl "Since opening" :id :events))
         (samples 0)
         (layouts 0) (paints 0) (uploads 0))
    (labels ((sample ()
               (setf (ui-label-text heading) (format nil "Sample ~D" (incf samples))
                     (ui-label-text size) (format nil "Content   ~D x ~D" (ui-w root) (ui-h root))
                     (ui-label-text events)
                     (format nil "Layouts ~D    Paints ~D    Uploads ~D"
                             (- (ui-layout-count root) layouts)
                             (- (ui-paint-count root) paints)
                             (- (ui-upload-count root) uploads))))
             (mark ()
               (setf layouts (ui-layout-count root)
                     paints (ui-paint-count root)
                     uploads (ui-upload-count root)
                     samples 0
                     (ui-label-text heading) "Baseline set"
                     (ui-label-text size) "Sample to compare"
                     (ui-label-text events) "Counting from here")))
      (ui-attach root
        (ui-scroll
          (ui-col :id :paint-meter :gap 6 :padding 8
            (ui-row :gap 6
              (ui-btn "Sample" #'sample :id :sample)
              (ui-btn "Set baseline" #'mark :id :mark))
            (ui-well :padding 6 heading size events)
            (ui-lbl "Counts at the start of each sample.")))))
    app))

(defun meter-body ()
  "Select one open meter for the Listener exercise. Refuse ambiguous edits."
  (let ((bodies
          (loop for win in (session:session-native-windows session:*active-session*)
                for app = (windows:native-window-app win)
                for node = (when (typep app 'ui-window-app)
                             (ui-find-node (ui-app-root app) :paint-meter))
                when node collect node)))
    (unless (= 1 (length bodies)) (error "Open exactly one Paint Meter."))
    (first bodies)))

(defun open-meter (engine)
  "Give this meter a native surface and make the session responsible for it."
  (let ((session session:*active-session*))
    (when (and session (eq engine (session:session-engine session)))
      (let ((win (windows:make-native-lisp-window engine (make-meter)
                                                  :app-id "handbook-paint-meter")))
        (push win (session:session-native-windows session))
        (session:reveal-window win)))))

(defun install-meter ()
  (when (menu:find-desktop-menu-item :handbook-paint-meter)
    (error "The Paint Meter menu ID is already in use."))
  (menu:ensure-desktop-menu-item :handbook-paint-meter
    :label "Paint Meter" :before :applications :action #'open-meter))

(generix.plugins:define-generix-plugin :handbook-paint-meter
  :version "1" :description "Measure the work behind a native window."
  :on-load #'install-meter)
