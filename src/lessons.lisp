;;;; Short recordings for the static readers. Only loaded after Generix.
;;;; No connection, worker, external program or running desktop is required.
(defpackage #:generix-handbook.lessons
  (:use #:cl)
  (:local-nicknames (#:ed #:generix.editor) (#:ny #:generix.nyxt-bridge)
                    (#:reg #:generix.protocol) (#:svc #:generix.service-manager)
                    (#:a #:generix.agentic) (#:s #:generix.side2)))
(in-package #:generix-handbook.lessons)

(defun form-choices ()
  ;; Record the reader's answer at each position, including parentheses,
  ;; whitespace and end of line. Never evaluate the buffer.
  (let* ((lines #("(* 2 (+ 3 4))" "(- 100 1)"))
         (buffer (ed:make-editor-buffer :text (format nil "~{~A~^~%~}" (coerce lines 'list)))))
    (labels ((form (row col &optional mark)
               (setf (ed:buffer-mark buffer) mark
                     (ed:buffer-cursor-line buffer) row
                     (ed:buffer-cursor-col buffer) col)
               (ed:buffer-form-at-point buffer)))
      (list :marked (form 0 12 (cons 0 5))
            :lines lines
            :forms (coerce
                    (loop for line across lines for row from 0 collect
                      (coerce (loop for col from 0 to (length line) collect (form row col)) 'vector))
                    'vector)))))

(defun splice-notes ()
  ;; Substitute just the window opener in a private registry. Both decoders
  ;; and the formatter are the desktop's. Browser replies are invented.
  (let ((reg::*commands* (make-hash-table :test #'eq))
        (ny::*message* ""))
    (setf (gethash 'ny::open-workbench reg::*commands*)
          (make-instance 'reg:command-descriptor :name (gensym) :function (constantly nil)))
    (labels ((wire (tag excerpt)
               (write-to-string
                (list tag (list "7" "Field notes" "https://example.invalid/proof" "web" excerpt))
                :pretty nil))
             (event (excerpt)
               (ny::workbench-note (second (ny::decode-event (wire "splice-workbench" excerpt))))))
      (let* ((start "PUBLIC HEADER. ")
             (prefix (concatenate 'string start (make-string (- 480 (length start)) :initial-element #\x)))
             (passage "SELECTED PASSAGE"))
        (list :prefix prefix :passage passage
              :desk (ny::workbench-note (second (ny::decode-reply :splice (wire "splice" prefix))))
              :preset (event passage)
              :empty (event prefix))))))

(defun service-choice (choice)
  ;; Fresh mock for each alternative. Do not publish random PIDs or wall time.
  (let ((b (svc:detect-service-backend :prefer :mock)))
    (assert (eq :mock (svc:svc-backend-kind b)))
    (when choice (assert (svc:svc-invoke-restart b 1 choice)))
    (let* ((rows (svc:svc-list-services b))
           (unit (find "syncthing" rows :test #'equal :key #'svc:service-name)))
      (list :choice choice :state (svc:service-state unit)
            :pid (if (svc:service-pid unit) "present" "absent")
            :running (count :running rows :key #'svc:service-state)
            :failed (count :failed rows :key #'svc:service-state)
            :faults (length (svc:svc-list-faults b))))))

(defun question-history ()
  ;; A model object with no transport. Project the same question twice,
  ;; then remove it from the lists visible to the desktop.
  (let* ((a::*desktop-thread* sb-thread:*current-thread*)
         (a::*agent-targets* nil) (a::*id-counter* (list 0))
         (a::*attention-items* nil) (a::*badges* nil) (a::*badge-level* :quiet)
         (a::*pending-count* 0) (a::*batch-depth* 0) (a::*batch-dirty* nil)
         (ep (make-instance 's::side2-cl-endpoint :name "Lamp" :socket-path "unused"))
         (daemon (make-instance 's:side2-daemon :id 101 :endpoint ep))
         (prompt (make-instance 's:side2-prompt :daemon daemon :id 7 :epoch 9))
         (history nil))
    (setf (s:side2-prompt-session-id prompt) 41
          (s:side2-prompt-question prompt) "Replace the reference image?"
          (s:side2-prompt-options prompt) '("Replace" "Keep"))
    (flet ((record-step (step)
             (push (list :step step :prompt (s:side2-prompt-status prompt)
                         :pending (length (a:list-pending-attention))
                         :history (map 'vector (lambda (item)
                                                 (list :id (a:attention-item-id item)
                                                       :status (a:attention-item-status item)
                                                       :resolution (a:attention-item-resolution item)))
                                       (a:list-attention-items)))
                   history)))
      (a:sync-side2-agents nil (list prompt))
      (record-step "First sync")
      (a:resolve-attention-item (first (a:list-pending-attention)) :dismiss)
      (record-step "Dismiss")
      (a:sync-side2-agents nil (list prompt))
      (record-step "Sync again")
      (a:sync-side2-agents nil nil)
      (record-step "Prompt absent"))
    (coerce (nreverse history) 'vector)))

(defun recordings (ids)
  (loop for (key id fn) in
        '((:editor "editor" form-choices)
          (:nyxt "nyxt" splice-notes)
          (:attention "attention" question-history)
          (:services "services" service-choices))
        when (member id ids :test #'equal)
          append (list key (funcall fn))))

(defun service-choices ()
  (map 'vector #'service-choice '(nil :mark-failed :retry-service :disable-service)))

(in-package #:generix-handbook)
