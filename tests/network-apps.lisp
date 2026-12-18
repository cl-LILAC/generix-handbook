(in-package #:generix-handbook)

(defun check-network-listing (page line)
  ;; Treat Markdown as data. Only run the test code in this file.
  (let ((body (uiop:read-file-string (at-root (format nil "pages/apps/~A.md" page))
                                     :external-format :utf-8)))
    (assert (search (format nil "~%```lisp~%~A~%```~%" line) body))))

(defun check-network-stories ()
  (check-network-listing "hacker-news"
    "(generix.hacker-news:hn-fetch-user (make-instance 'generix.hacker-news:mock-hn-backend) \"lisper\")")
  (let ((user (generix.hacker-news:hn-fetch-user
               (make-instance 'generix.hacker-news:mock-hn-backend) "lisper")))
    (multiple-value-bind (kind label) (generix.protocol:present-object user)
      (assert (eq kind 'generix.hacker-news:hn-user))
      (assert (equal "lisper (14820 karma)" label))))
  (let ((generix.hacker-news:*hn-mute-domains* '("quiet"))
        (generix.hacker-news:*hn-boost-predicates*
          (list (cons "LONG" (lambda (s) (> (generix.hacker-news:story-descendants s) 5)))
                (cons "SECOND" (constantly t)))))
    (flet ((story (title n)
             (generix.hacker-news:make-hn-story :title title :domain title :descendants n)))
      (let* ((stories (list (story "first" 6) (story "quiet" 40) (story "last" 20)))
             (kept (generix.hacker-news:hn-apply-filters stories :boosted-only-p t)))
        (assert (equal '("first" "last") (mapcar #'generix.hacker-news:story-title kept)))
        (assert (equal '("LONG" "LONG") (mapcar #'generix.hacker-news:story-boost-tag kept))))))
  (let ((state (generix.hacker-news:make-hn-local-state))
        (story (generix.hacker-news:make-hn-story :id 7 :descendants 12)))
    (generix.hacker-news:hn-mark-story-read state story)
    (assert (generix.hacker-news:hn-toggle-story-saved state story))
    (setf (generix.hacker-news:story-descendants story) 15)
    (generix.hacker-news:hn-decorate-story-with-state state story)
    (assert (= 3 (generix.hacker-news:story-new-comments-delta story)))
    (let ((old (first (generix.hacker-news:hn-saved-stories-list state))))
      (assert (= 12 (generix.hacker-news:story-descendants old)))
      (assert (not (generix.hacker-news:hn-toggle-story-saved state old)))
      (assert (generix.hacker-news:story-read-p old))))
  (let ((comments (loop for depth in '(0 1 2 1 0)
                        collect (generix.hacker-news:make-hn-comment :depth depth))))
    (setf (generix.hacker-news:comment-collapsed-p (first comments)) t)
    (assert (equal '(3 0) (mapcar #'cdr (generix.hacker-news:hn-visible-comments comments))))))

(defun check-network-browser ()
  ;; Exercise decoding and presentation identity without starting the bridge.
  (let ((generix.nyxt-bridge::*resources* (make-hash-table :test 'equal))
        (generix.nyxt-bridge::*buffers* nil)
        (generix.nyxt-bridge::*active* nil)
        (generix.nyxt-bridge::*bookmarks* nil)
        (generix.nyxt-bridge::*history* nil)
        (generix.nyxt-bridge::*message* "")
        (row '("7" "A proof" "https://example.invalid/" "web" "First lemma")))
    (flet ((snapshot (&rest rows)
             (generix.nyxt-bridge::decode-reply
              :snapshot (write-to-string (list "snapshot" "7" rows nil nil) :pretty nil))))
      (assert (handler-case (progn (snapshot row row) nil) (error () t)))
      (generix.nyxt-bridge::publish-snapshot "demo" (snapshot row))
      (let ((item (generix.nyxt-bridge:active-nyxt-buffer)))
        (assert (equal "A proof" (generix.nyxt-bridge:nyxt-title item)))
        (generix.nyxt-bridge::publish-snapshot
         "demo" (snapshot '("7" "Revised" "https://example.invalid/" "web" "Second lemma")))
        (assert (eq item (first (generix.nyxt-bridge:nyxt-buffers))))
        (assert (equal "Revised" (generix.nyxt-bridge:nyxt-title item)))
        (generix.nyxt-bridge::publish-snapshot "other" (snapshot row))
        (assert (not (eq item (generix.nyxt-bridge:active-nyxt-buffer))))))))

(defun check-network-conversation ()
  (let* ((generix.llm-chat::*llm-id-counter* 0)
         (m (generix.llm-chat:make-llm-message :role :user :content "Explain."
                                               :attachments '((:buffer "example" "(+ 2 3)"))))
         (reply (generix.llm-chat:make-llm-message :role :assistant :content "Five."))
         (conv (generix.llm-chat:make-llm-conversation :id "parent" :messages (list m reply)))
         (branch (generix.llm-chat:fork-conversation conv 0))
         (history (generix.llm-chat:conversation-messages branch)))
    (assert (equal "parent" (generix.llm-chat:conversation-parent-id branch)))
    (assert (= 1 (length history)))
    (assert (not (eq m (first history))))
    (dolist (encode (list #'generix.llm-chat::%format-openai-messages
                          #'generix.llm-chat::%format-ollama-messages))
      (let* ((rows (funcall encode history "Be brief."))
             (text (cdr (assoc "content" (aref rows 1) :test #'equal))))
        (assert (= 2 (length rows)))
        (assert (< (search "example" text) (search "(+ 2 3)" text) (search "Explain." text))))))
  (let ((line "data: {\"choices\":[{\"delta\":{\"content\":\"Dim\"}}]}"))
    (check-network-listing "llm-studio"
      (format nil "(getf (generix.llm-chat:parse-openai-sse-line ~S) :content)" line))
    (assert (equal "Dim" (getf (generix.llm-chat:parse-openai-sse-line line) :content)))
    (assert (getf (generix.llm-chat:parse-openai-sse-line "data: [DONE]") :done)))
  ;; Install only a dynamically scoped handoff. Never open the real studio.
  (let* ((seen nil)
         (generix.llm-chat:*llm-illustrate-fn* (lambda (prompt) (setf seen prompt))))
    (generix.llm-chat:llm-illustrate-turn (make-string 400 :initial-element #\x))
    (assert (= 360 (length seen)))))

(defun check-network-render ()
  (check-network-listing "diffusion-studio"
    "(generix.diffusion-studio:diffusion-append-lora \"bridge <lora:ink:0.4>\" \"ink\" :weight 0.9)")
  (dolist (name '("ink" "Ink"))
    (let ((prompt "bridge <lora:ink:0.4>"))
      (assert (equal prompt (generix.diffusion-studio:diffusion-append-lora prompt name :weight 0.9)))))
  (check-network-listing "diffusion-studio"
    "(generix.diffusion-studio:diffusion-append-snippet \"a footbridge at midnight\" \"night\")")
  (assert (equal "a footbridge at midnight"
                 (generix.diffusion-studio:diffusion-append-snippet "a footbridge at midnight" "night")))
  ;; The default mock writes demo PNGs on initialization and after submission.
  ;; Both switches are required for an entirely in-memory exercise.
  (let* ((b (make-instance 'generix.diffusion-studio:mock-diffusion-backend
                           :seed-demo-p nil :auto-complete-p nil))
         (jobs (generix.diffusion-studio:diff-submit-job
                b '(:prompt "blue bridge" :seed 42) :batch-count 3)))
    (assert (equal '(42 43 44) (mapcar #'generix.diffusion-studio:job-seed jobs)))
    (assert (equal '(:running :queued :queued) (mapcar #'generix.diffusion-studio:job-status jobs)))
    (assert (generix.diffusion-studio:diff-cancel-queued b))
    (assert (equal '(:running :cancelled :cancelled) (mapcar #'generix.diffusion-studio:job-status jobs)))
    (assert (equal (list (first jobs)) (generix.diffusion-studio:mock-backend-queue b)))
    (assert (null (generix.diffusion-studio:mock-backend-history b)))))

(defun run-network-apps-tests ()
  "Check the reader, browser, chat and image chapters using synthetic data."
  (check-network-stories)
  (check-network-browser)
  (check-network-conversation)
  (check-network-render)
  t)
