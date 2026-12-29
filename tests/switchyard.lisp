(in-package #:generix-handbook)

(defpackage #:generix-handbook.switchyard-test
  (:use #:cl)
  (:local-nicknames (#:sy #:generix.switchyard-app) (#:ui #:generix.ui)))
(in-package #:generix-handbook.switchyard-test)

(defun sample (topic)
  (ecase topic
    (:hosts "{\"hosts\":[
      {\"id\":\"cedar\",\"name\":\"Cedar\",\"kind\":\"workstation\",\"verification\":{\"state\":\"verified\"}},
      {\"id\":\"ash\",\"name\":\"Ash\",\"kind\":\"builder\",\"verification\":{\"state\":\"verified\"}}]}")
    (:fleet "{\"hosts\":[
      {\"id\":\"cedar\",\"name\":\"Cedar\",\"hostname\":\"cedar-lab\",\"observation\":{\"freshness\":\"fresh\"}}]}")
    (:android "{\"devices\":[
      {\"device_id\":\"pocket\",\"name\":\"Pocket\",\"model\":\"Slate\",\"online\":true}]}")
    (:leases "{\"ledgers\":[
      {\"device\":\"Cedar\",\"state\":\"held\",\"current\":{\"lease_id\":\"hold-7\",\"owner\":\"Team Blue\",\"scope\":\"Image check\"}},
      {\"device\":\"Pocket\",\"state\":\"held\",\"current\":{\"lease_id\":\"hold-8\",\"suspect\":true,
        \"owner\":\"Team Red\",\"scope\":\"Display test\"}}]}")
    (:compute "{\"hosts\":[
      {\"host_id\":\"cedar\",\"hostname\":\"cedar-lab\",\"logical_cpus\":12,\"usable_ram_mib\":4096,\"eligible_now\":true}]}")
    (:artifacts "{\"artifacts\":[
      {\"id\":\"report-1\",\"title\":\"Image report\",\"project\":\"Demo\",\"filename\":\"report.txt\",\"size_bytes\":123}]}")
    (:drops "{\"drops\":[
      {\"id\":\"drop-1\",\"kind\":\"file\",\"filename\":\"notes.txt\",\"title\":\"notes.txt\",\"size_bytes\":42,\"origin_host\":\"cedar\",\"source\":\"cli\",\"pinned\":false}]}")
    (:jobs "{\"tickets\":[{\"ticket_id\":\"job-1\",\"status\":\"queued\",\"owner\":\"Team Green\"}]}")))

(defun publish (topics source)
  ;; Hand the poller a finished fetch. Keep the scheduling branch unreachable.
  (assert (and (< 0 sy::*next-poll*) (not sy::*want-desk*)))
  (setf sy::*job* (sy::make-fetch :full :jobs
                   :results (loop for topic in topics collect (sy::fetch-topic topic source))))
  (sy::poll-switchyard nil 0)
  (assert (null sy::*job*)))

(defun broken-leases (topic)
  (ecase topic (:leases "{}")))

(defun call-with-desk (callback &key (tab 0) failed-leases embedded)
  ;; Construction normally starts a worker. A reserved full fetch coalesces
  ;; that request. Bind a private source as a second line of isolation.
  (let* ((sy:*switchyard-source* #'sample)
         (sy:*switchyard-open-url-fn* (lambda (&rest args) (error "Unexpected open ~S" args)))
         (sy::*rows* (make-hash-table))
         (sy::*errors* (make-hash-table))
         (sy::*interned* (make-hash-table :test 'equal))
         (sy::*badge* "No data") (sy::*badge-state* :unknown) (sy::*rail-badge* nil)
         (sy::*desk-windows* nil) (sy::*embedded-desks* (make-hash-table))
         (sy::*want-desk* nil) (sy::*next-poll* most-positive-fixnum)
         (reserved (sy::make-fetch :full :jobs))
         (sy::*job* reserved)
         (app (make-instance 'sy:switchyard-desk-app :embedded embedded)))
    (unwind-protect
         (progn
           (assert (eq reserved sy::*job*))
           (publish (loop for (topic) in sy::*feeds*
                          when (or embedded (not (eq topic :jobs))) collect topic)
                    #'sample)
           (when failed-leases (publish '(:leases) #'broken-leases))
           (setf (ui:ui-selected-index (sy::desk-tabs app)) tab)
           (funcall callback app))
      (generix.windows:app-window-closing app nil))))

(defun exercise (app)
  (flet ((rows (i) (ui:ui-rows (nth i (sy::desk-tables app))))
         (status () (ui:ui-label-text (sy::desk-status app))))
    (assert (= 5 (length (sy::desk-tables app))))
    (assert (equal "notes.txt" (second (first (rows 4)))))
    (assert (equal "Read-only fleet snapshot" (status)))
    (assert (equal (mapcar #'rest (rows 0))
                   '(("Cedar" "Host" "cedar-lab" "fresh")
                     ("Ash" "Host" "ash" "verified")
                     ("Pocket" "Android" "Slate" "Online"))))
    (assert (equal (mapcar #'rest (rows 1))
                   '(("Cedar" "Held" "Team Blue" "Image check")
                     ("Pocket" "Suspect" "Team Red" "Display test"))))
    (assert (equal (cdar (rows 2)) '("cedar-lab" "12" "4096" "Available")))
    (assert (eq (caar (rows 0)) (caar (rows 2))))
    (assert (not (eq (caar (rows 0)) (caar (rows 1)))))
    (assert (equal "hold-7" (sy:sy-id (caar (rows 1)))))
    (assert (equal "1 alert" sy::*badge*))
    (assert (equal "2 BUSY" (sy:switchyard-workbench-badge)))
    (setf (ui:ui-value (sy::desk-filter-input app)) "LaB")
    (assert (and (= 1 (length (rows 0))) (null (rows 1)) (rows 2)))
    (setf (ui:ui-value (sy::desk-filter-input app)) "")
    (let ((lease (caar (rows 1))))
      (publish '(:leases) #'broken-leases)
      (assert (equal "Unavailable: leases. Showing last received data." (status)))
      (assert (eq lease (caar (rows 1))))
      (assert (equal "Offline" sy::*badge*))
      (assert (equal "1 UP" (sy:switchyard-workbench-badge)))
      (publish '(:leases) (constantly "{\"ledgers\":[]}"))
      (assert (equal "Read-only fleet snapshot" (status)))
      (assert (null (rows 1)))
      (assert (equal "0 held" sy::*badge*)))
    (assert (equal "Blocked" (sy::lease-state
                              (generix.json:parse-json
                               "{\"blocked\":{},\"current\":{\"suspect\":true}}"))))))

(in-package #:generix-handbook)

(defun call-with-switchyard-fixture (callback &key (tab 0) failed-leases)
  "Call CALLBACK with a standalone synthetic Desk, e.g. :tab 1 :failed-leases t."
  (generix-handbook.switchyard-test::call-with-desk callback :tab tab :failed-leases failed-leases))

(defun run-switchyard-tests ()
  (call-with-switchyard-fixture #'generix-handbook.switchyard-test::exercise)
  (generix-handbook.switchyard-test::call-with-desk
   (lambda (app)
     (let ((tables (generix.switchyard-app::desk-tables app)))
       (assert (= 6 (length tables)))
       (assert (equal "job-1" (second (first (generix.ui:ui-rows (sixth tables))))))))
   :embedded t)
  t)
