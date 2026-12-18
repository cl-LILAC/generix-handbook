;;;; Run through make try-writers. No discovery, TCP transport or terminal input.
(require :asdf)
(let ((profile (uiop:getenv "HANDBOOK_PROFILE"))
      (runtime (uiop:getenv "XDG_RUNTIME_DIR")))
  (unless (and profile (equal profile (uiop:getenv "HOME"))
               runtime (uiop:string-prefix-p "/tmp/writers-" runtime))
    (error "Use make try-writers to start a fresh practice daemon.")))
(asdf:load-asd (truename (merge-pathnames "cl-side2.asd"
                            (uiop:ensure-directory-pathname (uiop:getenv "CL_SIDE2_DIR")))))
(asdf:load-system :cl-side2 :verbose nil)
(defpackage #:two-writers
  (:use #:cl) (:local-nicknames (#:s #:cl-side2)))
(in-package #:two-writers)

(defun await (client ready)
  (let ((deadline (+ (s:monotonic-ms) 5000)))
    (loop until (funcall ready) do
      (when (>= (s:monotonic-ms) deadline) (error "SIDE2 response timed out"))
      (s:client-poll client (s:monotonic-ms))
      (sleep .002))))

(defun call-with-reader (function)
  (let* ((link (s:make-ws-unix-transport
                :socket-path (concatenate 'string (uiop:getenv "XDG_RUNTIME_DIR") "/ws")
                :subprotocol s:+ws-subprotocol-v2+))
         (client (s:make-client :transport link :protocol :v2)))
    (unwind-protect
         (progn (s:client-connect client)
                (await client (lambda () (s:client-connected-p client)))
                (funcall function client))
      (s:client-disconnect client))))

;; Block only in this short-lived script. A UI would pump both clients in its event loop.
(defun rpc (client operation &rest args)
  (let (done value failure)
    (apply operation client
           (append args (list :on-success (lambda (result) (setf value result done t))
                              :on-error (lambda (reason) (setf failure reason done t)))))
    (await client (lambda () done))
    (if failure (error failure) value)))

(defun number-at (object field) (s:parse-u64-id (s:jget object field)))
(defun revision (snapshot) (number-at snapshot "workspace_rev"))
(defun tab (snapshot id)
  (or (find id (s:jget snapshot "tabs") :key (lambda (row) (number-at row "tab_id")))
      (error "Missing practice tab")))
(defun expect-title (client id title)
  (let ((copy (rpc client #'s:get-workspace)))
    (assert (equal title (s:jget (tab copy id) "title")))
    copy))

;; Only our fixture has this shape. Replacing a real tab this way could drop other panes.
(defun update (client id copy title)
  (assert (= 1 (length (s:jget (tab copy id) "nodes"))))
  (rpc client #'s:update-tab id (revision copy) (vector (s:jhash "origin" 0)) 0
       :title title))

(defun expect-conflict (client id copy title)
  (handler-case (progn (update client id copy title) (error "Stale edit succeeded"))
    (s:side2-rpc-error (e)
      (assert (equal "revision_conflict" (s:side2-rpc-error-code e))))))

(defun experiment (a b)
  (let* ((space (number-at (rpc a #'s:create-space "Press" :cwd (uiop:getenv "HOME"))
                           "space_id"))
         (id (number-at (rpc a #'s:create-tab space :title "Index") "tab_id"))
         (first (expect-title a id "Index"))
         (draft (expect-title b id "Index")))
    (assert (= (revision first) (revision draft)))
    (format t "~&A and B read Index at the same revision.~%")
    (rpc a #'s:rename-tab id "Proof")
    (assert (< (revision draft) (revision (expect-title a id "Proof"))))
    (expect-conflict b id draft "Plate")
    (expect-title a id "Proof")
    (format t "B updates from Index. revision_conflict leaves Proof.~%")
    (rpc b #'s:rename-tab id "Plate")
    (let ((before (expect-title b id "Plate")))
      (format t "B sends only a rename. Plate wins.~%")
      (assert (= (revision before) (revision (expect-title a id "Plate"))))
      (rpc a #'s:rename-space space "Bindery")
      (expect-conflict b id before "Cover")
      (let ((now (expect-title b id "Plate")))
        (assert (< (revision before) (revision now)))
        ;; Permit a fresh edit only after checking the whole practice tab.
        (assert (equalp (tab before id) (tab now id)))
        (format t "A renames the space. Same tab, new revision, another conflict.~%")
        (update b id now "Cover")))
    (expect-title a id "Cover")
    (call-with-reader
     (lambda (c)
       (expect-title c id "Cover")
       (let ((terminals (s:jget (rpc c #'s:list-terminals) "terminals")))
         (assert (and (vectorp terminals) (zerop (length terminals)))))
       (format t "A fresh reader sees Cover. No terminal sessions.~%")))))

(call-with-reader (lambda (a) (call-with-reader (lambda (b) (experiment a b)))))
