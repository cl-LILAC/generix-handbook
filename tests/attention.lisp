(in-package #:generix-handbook)

(defpackage #:generix-handbook.attention-test
  (:use #:cl)
  (:local-nicknames (#:a #:generix.agentic) (#:s #:generix.side2)
                    (#:b #:generix.agent-bus) (#:w #:generix.worker)))

(in-package #:generix-handbook.attention-test)

(defun check-mirror ()
  "Project a question from an inert endpoint, then lose sight of its daemon."
  (let* ((ep (make-instance 's::side2-cl-endpoint :name "Lamp" :socket-path "unused"))
         (s::*endpoints* (list ep))
         (daemon (make-instance 's:side2-daemon :id 101 :endpoint ep))
         (prompt (make-instance 's:side2-prompt :daemon daemon :id 7 :epoch 9)))
    (setf (s:endpoint-daemon ep) daemon
          (s:endpoint-state ep) :connected
          (s:side2-daemon-prompts daemon) (list prompt)
          (s:side2-prompt-session-id prompt) 41
          (s:side2-prompt-question prompt) "Replace the reference image?"
          (s:side2-prompt-options prompt) '("Replace" "Keep"))
    (a:sync-side2-agents)
    (let ((item (first (a:list-pending-attention))))
      (assert (eq :question (a:attention-item-kind item)))
      (assert (eq prompt (a:attention-item-payload-object item)))
      (assert (not (assoc :approve (a:attention-item-actions item))))
      ;; Even though our local projection is connected, the endpoint has no client.
      (multiple-value-bind (ok why) (a:resolve-attention-item item :option-1)
        (assert (and (null ok) (search "not connected" why))))
      (assert (eq :pending (a:attention-item-status item)))
      (a:resolve-attention-item item :dismiss)
      (assert (null (a:list-pending-attention)))
      (assert (eq :open (s:side2-prompt-status prompt))))
    (a:sync-side2-agents)
    (let ((again (first (a:list-pending-attention))))
      (assert (eq prompt (a:attention-item-payload-object again)))
      (setf (s:endpoint-state ep) :disconnected)
      (a:sync-side2-agents)
      (assert (null (s:side2-open-prompts)))
      (assert (eq :answered-elsewhere (a:attention-item-resolution again)))
      (assert (eq :open (s:side2-prompt-status prompt)))
      (assert (null (a:list-pending-attention)))
      (assert (equal '((2 :answered-elsewhere) (1 :dismiss))
                     (loop for item in (a:list-attention-items)
                           when (eq :question (a:attention-item-kind item))
                             collect (list (a:attention-item-id item)
                                           (a:attention-item-resolution item))))))))

(defun check-actions ()
  "A normal return settles the item, even if the callback returned NIL."
  (flet ((ask (fn)
           (a:enqueue-attention-item :title "Replace?" :notify nil
                                     :actions (list (cons :approve fn)))))
    (let ((item (ask (constantly nil))))
      (assert (eq item (a:resolve-attention-item item :approve)))
      (assert (eq :approve (a:attention-item-resolution item))))
    (let ((item (ask (lambda (item) (declare (ignore item)) (error "Offline")))))
      (assert (null (a:resolve-attention-item item :approve)))
      (assert (eq :pending (a:attention-item-status item)))
      (assert (eq item (a:resolve-attention-item item :deny)))
      (assert (eq :deny (a:attention-item-resolution item))))))

(defun check-roster ()
  "Re-register a bus ID without carrying forward the old branch."
  (let ((b::*agents* (make-hash-table :test #'equal)) (b::*events* nil) (b::*event-id* 0))
    (b:bus-register-agent "lee" :branch "icons" :state :working)
    (b:bus-register-agent "lee" :state :waiting)
    (let ((rows (b:bus-list-agents)))
      (assert (= 1 (length rows)))
      (assert (eq :waiting (b:agent-state (first rows))))
      (assert (null (b:agent-branch (first rows)))))
    (assert (null (a:list-pending-attention)))
    (assert (b:bus-unregister-agent "lee"))
    (assert (null (b:bus-list-agents)))))

(defun check-worker-label ()
  (flet ((sample (ok)
           (w:make-worker-eval-result :worker-name "Lamp" :value-str "0" :ok-p ok)))
    (assert (equal (multiple-value-list (generix.protocol:present-object (sample t)))
                   (multiple-value-list (generix.protocol:present-object (sample nil)))))))

(defun generix-handbook::run-attention-tests ()
  "Exercise isolated models, without a running desktop, daemon or bus."
  (let ((a::*desktop-thread* sb-thread:*current-thread*)
        (a::*agent-targets* nil) (a::*id-counter* (list 0))
        (a::*attention-items* nil) (a::*badges* nil) (a::*badge-level* :quiet)
        (a::*pending-count* 0) (a::*batch-depth* 0) (a::*batch-dirty* nil))
    (check-roster)
    (check-mirror)
    (check-actions)
    (check-worker-label)
    t))

(in-package #:generix-handbook)
