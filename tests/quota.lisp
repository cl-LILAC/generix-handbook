(in-package #:generix-handbook)

(defun quota-sample-data ()
  "{\"schema_version\":1,\"providers\":[
                  {\"id\":\"codex\",\"model\":\"Demo\",\"plan\":\"Test\",\"source_host\":\"oak\",
                   \"quota_captured_at\":1000,\"captured_at\":8199,\"items\":[
                    {\"key\":\"short\",\"label\":\"Short\",\"kind\":\"percent\",\"available\":true,
                     \"remaining_pct\":55,\"raw_remaining_pct\":12,\"resets_at\":8260},
                    {\"key\":\"long\",\"label\":\"Long\",\"kind\":\"percent\",\"available\":true,
                     \"remaining_pct\":67,\"resets_at\":9000},
                    {\"key\":\"reserve\",\"label\":\"Reserve\",\"kind\":\"percent\",\"available\":true,
                     \"remaining_pct\":0,\"primary\":false},
                    {\"key\":\"unknown\",\"label\":\"Other\",\"kind\":\"percent\",\"available\":false,
                     \"remaining_pct\":0},
                    {\"key\":\"credits\",\"label\":\"Credits\",\"kind\":\"credits\",\"available\":true,
                     \"display_value\":\"8 units\"}]}]}")

(defun run-quota-tests ()
  "Use only in-memory JSON, a private model and offscreen rendering."
  (let* ((provider (make-instance 'generix.ai-quota:ai-quota-provider
                                  :id "codex" :name "Codex"))
         (generix.ai-quota::*providers* (list provider))
         (generix.ai-quota:*stale-seconds* 7200)
         (generix.ai-quota::*blink-lit* nil)
         (generix.ai-quota::*snapshot-stamp* nil)
         (generix.ai-quota::*snapshot-path* nil)
         (generix.ai-quota::*snapshot-ino* -1)
         (generix.ai-quota::*snapshot-mtime* -1)
         (generix.ai-quota::*snapshot-size* -1)
         (text (quota-sample-data)))
    (labels ((install (json)
               (generix.ai-quota::install-snapshot (generix.ai-quota:parse-json json)))
             (advance (now) (generix.ai-quota::update-provider provider now))
             (row (index)
               (generix.ui:ui-children
                (nth index (generix.ui:ui-children (generix.ai-quota::quota-details provider)))))
             (texts (index)
               (loop for node in (row index)
                     when (eq (type-of node) 'generix.ui:ui-label) collect (generix.ui:ui-label-text node)))
             (meter (index)
               (find-if (lambda (node) (typep node 'generix.ai-quota::quota-meter)) (row index)))
             (pixels ()
               (let ((canvas (generix.canvas:make-rgba-canvas 36 36)))
                 (unwind-protect
                      (progn
                        (generix.canvas:canvas-clear canvas #x000000FF)
                        (generix.ai-quota::render-quota-bar-rings
                         canvas 0 0 36 36 (generix.theme:find-theme :motif-crimson))
                        (loop for i below (* 36 36)
                              collect (sb-sys:sap-ref-32 (generix.canvas:canvas-sap canvas) (* i 4))))
                   (generix.canvas:destroy-rgba-canvas canvas)))))
      ;; Deliver a completed parse without opening a file or starting a worker.
      (let ((generix.ai-quota::*async-parse-lock* (sb-thread:make-mutex))
            (generix.ai-quota::*async-parse-result*
              (list :ok (generix.ai-quota:parse-json text) "example" 3 42 77))
            (generix.ai-quota::*snapshot-message* "Waiting for status.json"))
        (assert (generix.ai-quota::%drain-async-snapshot))
        (assert (null generix.ai-quota::*async-parse-result*))
        (assert (equal "Collector snapshot" generix.ai-quota::*snapshot-message*)))
      (advance 8199)
      (let* ((short (first (generix.ai-quota:provider-buckets provider)))
             (initial (pixels)))
        (assert (equal (texts 0) '("12%" "Demo  /  Test  /  oak" "Current")))
        (assert (equal (texts 1) '("12%" "Resets in 0h 02m")))
        (assert (and (meter 3) (equal (texts 3) '("0%" ""))))
        (assert (and (not (meter 4)) (equal (texts 4) '("—" ""))))
        (assert (and (not (meter 5)) (equal (texts 5) '("8 units" ""))))
        (advance 8200)
        (assert (eq :stale (generix.ai-quota:quota-state provider)))
        (assert (equal (texts 1) '("12%" "Resets in 0h 01m")))
        (advance 8260)
        (assert (equal (texts 1) '("100%" "Reset passed")))
        (assert (equal (texts 0) '("67%" "Demo  /  Test  /  oak" "Stale · reset passed")))
        (assert (not (equal initial (pixels))))
        (assert (= 12 (generix.ai-quota::raw-percent (generix.ai-quota::bucket-record short))))
        (assert (handler-case (progn (install "{\"schema_version\":2,\"providers\":[]}") nil)
                  (error () t)))
        (assert (= 67 (generix.ai-quota:remaining-percent provider)))
        (install text)
        (assert (eq short (first (generix.ai-quota:provider-buckets provider))))
        ;; A fresh timestamp with no percentages leaves the same empty dial
        ;; as an available zero. Only the detail value resolves the ambiguity.
        (install "{\"schema_version\":1,\"providers\":[{\"id\":\"codex\",\"captured_at\":9000,
                  \"items\":[{\"key\":\"reserve\",\"label\":\"Reserve\",\"kind\":\"percent\",
                  \"available\":true,\"primary\":false,\"remaining_pct\":0}]}]}")
        (advance 9000)
        (assert (equal (texts 0) '("0%" "" "Current")))
        (let ((empty (pixels)))
          (assert (not (equal initial empty)))
          (install "{\"schema_version\":1,\"providers\":[{\"id\":\"codex\",\"captured_at\":9000,\"items\":[]}]}")
          (advance 9000)
          (assert (equal (texts 0) '("—" "" "Current")))
          (assert (equal empty (pixels))))
        (install "{\"schema_version\":1,\"providers\":[]}")
        (advance 9000)
        (assert (equal (texts 0) '("—" "" "Awaiting data"))))
      ;; Metadata comparisons only. Never call READ-SNAPSHOT or REFRESH-QUOTA.
      (assert (generix.ai-quota::%stamp-matches-p "example" 3 42 77))
      (assert (not (generix.ai-quota::%stamp-matches-p "example" 4 42 77)))))
  t)
