(in-package #:generix-handbook)

(defparameter *ruby-code*
  "      (asm
        (ld :a (:@ #xFE0B))
        (and-a #xF8)
        (or-a 5)
        (ld (:@ #xFE0B) :a))")

(defun ruby-source ()
  ;; Build a local variant from trusted Generix source without editing that checkout.
  (let* ((source (uiop:read-file-string
                  (merge-pathnames "apps/chroma/goal-game.lisp" *generix*)
                  :external-format :utf-8))
         (start (search "(defchroma-program chroma-slime-arena" source))
         (name-end (+ start (length "(defchroma-program chroma-slime-arena")))
         (marker "      (gcall SLIME_SYNC_OAM)")
         (insert (+ (search marker source :start2 start) (length marker)))
         (end (search "(defun build-chroma-slime-arena" source :start2 insert)))
    (assert end)
    (format nil "(defchroma-program ruby-arena~A~%~A~A"
            (subseq source name-end insert) *ruby-code* (subseq source insert end))))

(defun run-ruby-tests ()
  (assert (search *ruby-code* (uiop:read-file-string (at-root "pages/studio-palette.md"))))
  (let* ((chroma:*active-chroma-program* nil)
         (generix.gbc-studio:*active-gbc-studio* nil)
         (m (generix.gbc-studio:make-sameboy-machine :model :cgb-e)))
    (unwind-protect
         (let* ((editor (make-instance 'chroma:ui-chroma-code-editor
                                       :machine m :text (ruby-source)))
                (result (chroma:code-editor-build-and-run editor)))
           (assert (string= (chroma:program-name result) "RUBY-ARENA"))
           (reach-arena-capture m)
           (when (uiop:getenvp "HANDBOOK_CAPTURE")
             (generix.gbc-studio:gbc-capture-screen-png
              m (ensure-directories-exist (at-root "build/captures/ruby.png"))))
           (dotimes (i 64)
             (let ((oam (generix.gbc-studio:gbc-read-region m :oam 0 20)))
               (when (zerop i) (format t "~&Ruby OAM ~{~2,'0X ~}~%" (coerce oam 'list)))
               (assert (equal '(0 1 5 1 1)
                              (loop for slot below 5 collect
                                (logand 7 (aref oam (+ 3 (* slot 4))))))))
             (generix.gbc-studio:gbc-step-frame m))
           (format t "~&One ruby slime held its palette for 64 turns.~%"))
      (generix.gbc-studio:gbc-close m))))
