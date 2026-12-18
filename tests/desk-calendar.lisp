(in-package #:generix-handbook)

(defun run-desk-calendar-tests ()
  "Use only throwaway calendars. Prove which edits the note and occurrences follow."
  (let* ((dir (uiop:ensure-directory-pathname
               (sb-posix:mkdtemp (namestring (at-root "build/agenda-XXXXXX")))))
         (generix.calendar:*daily-notes-directory* dir)
         (generix.calendar:*calendar-directory* dir)
         (store (generix.calendar:make-local-ics-backend :directory dir))
         (second (generix.calendar:make-local-ics-backend :directory dir :default-file "shared.ics"))
         (date (generix.ui:make-calendar-date 2028 2 29)))
    (unwind-protect
         (labels ((meeting (uid title &optional repeat)
                    (generix.calendar:make-calendar-event
                     :uid uid :summary title
                     :dtstart (generix.calendar:make-ics-datetime 2028 2 29 :hour 9)
                     :dtend (generix.calendar:make-ics-datetime 2028 2 29 :hour 10)
                     :rrule repeat))
                  (agenda () (generix.calendar:backend-events-in-range store date date))
                  (note () (generix.calendar:ensure-daily-note date :events (agenda))))
           (assert (equal "2028-02-29" (generix.ui:calendar-date-iso date)))
           (generix.calendar:backend-save-event store (meeting "one" "Handbook reading"))
           (multiple-value-bind (path new) (note)
             (assert (and new (equal path (merge-pathnames "2028-02-29.md" dir))))
             (let ((text (uiop:read-file-string path)))
               (assert (search "Handbook reading" text))
               (generix.calendar:backend-save-event store (meeting "two" "Follow-up" "FREQ=DAILY;COUNT=2"))
               (assert (= 2 (length (agenda))))
               (assert (not (nth-value 1 (note))))
               (assert (equal text (uiop:read-file-string path)))))
           (let ((tomorrow (generix.ui:calendar-date-shift date 1)))
             (assert (equal '("two") (mapcar #'generix.calendar:event-uid
                                              (generix.calendar:backend-events-in-range
                                               store tomorrow tomorrow)))))
           ;; Two calendars, the same UID. The stock delete has no filename argument.
           (generix.calendar:backend-save-event second (meeting "two" "A separate copy"))
           (assert (= 3 (length (generix.calendar:backend-load-events store))))
           (assert (generix.calendar:backend-delete-event store "two"))
           (assert (equal '("one") (mapcar #'generix.calendar:event-uid
                                            (generix.calendar:backend-load-events store))))
           (assert (null (generix.calendar:parse-ics-file (merge-pathnames "shared.ics" dir))))
           (format t "~&[PASS] February 29, note snapshot, event recurrence and cross-file UID deletion.~%"))
      (uiop:delete-directory-tree dir :validate t))))
