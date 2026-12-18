(in-package #:generix-handbook)

;; Only these local files may be embedded. An author cannot use Markdown to
;; read arbitrary paths from the build machine. No generated art or mock UI.
(defparameter *figures*
  '(("chroma" "look"
     ("studio" "LAB · OAM" "Slime Arena paused on game turn 159. The selected slime is sprite 2. Read its row on the right."))
    ("chroma" "turn-yellow"
     ("palette" "Before" "MAKE · PAL with the green swatch selected. The three channels read 7, 28 and 13.")
     ("recolored" "After" "One frame after setting R5 to 31. All four slimes are yellow. The knight still uses palette 0."))
    ("studio-anatomy" "decks"
     ("studio" "LAB" "The inspector shows object attribute memory. Sprite 2 is selected.")
     ("palette" "MAKE" "The palette editor takes the right pane. The same game is paused on the left.")
     ("code" "HACK" "The starter buffer contains sample forms. The game and selection are unchanged."))
    ("chroma-game" "latch"
     ("spark" "Moving" "A lilac spark travels to the right.")
     ("miss" "Miss" "A held outside the gate. The spark is amber.")
     ("catch" "Catch" "A held in the gate. The spark is green."))
    ("studio-extension" "drawer"
     ("drawer" "Workbench" "The Slime drawer reads game turn 159 in SameBoy. Slot 2 matches the Studio selection in chapter 1."))
    ("studio-palette" "proof"
     ("ruby" "Ruby Arena" "A new build gives only sprite 2 the red palette. The other three still use green."))))

(defparameter *examples*
  '(("studio-anatomy" "window-tour.lisp" "load-studio.lisp")
    ("chroma-cartridge" "latch.chroma.lisp")
    ("chroma-game" "latch.chroma.lisp")
    ("studio-live" "latch.chroma.lisp")
    ("studio-automation" "studio_probe.py")
    ("studio-extension" "inspect-slimes.lisp")
    ("studio-design" "two-windows.lisp" "load-studio.lisp")))

(defun examples-for (id) (cdr (assoc id *examples* :test #'equal)))

(defparameter *studio-ui* "apps/gbc-studio/studio-ui.lisp")

(defun constructor-line (lines id)
  ;; The widget registry is local to the constructor. Match a complete keyword
  ;; in a construction form, skipping earlier lookups and later callbacks.
  (let* ((key (concatenate 'string ":" id))
         (hits (loop for line in lines for n from 1
                     when (and (member key (uiop:split-string line :separator " ()") :test #'equalp)
                               (some (lambda (marker) (search marker line :test #'char-equal))
                                     '(":id " "(btn " "(chroma-tab " "(hack-tab " ":commit-bar-id ")))
                       collect n)))
    (unless (= 1 (length hits)) (error "Check widget ~A in ~A. Found lines ~S" key *studio-ui* hits))
    (first hits)))

(defun captured-widgets ()
  "Read the widget bounds recorded by tests/window.lisp with the three Studio views."
  (let ((lines (uiop:read-file-lines (merge-pathnames *studio-ui* *generix*) :external-format :utf-8)))
    (map 'vector
         (lambda (line)
           (destructuring-bind (view id class x y width height) (uiop:split-string line)
             (list :view view :id id :class class
                   :source (concatenate 'string "generix/" *studio-ui*)
                   :source-line (constructor-line lines id)
                   :rect (map 'vector #'parse-integer (list x y width height)))))
         (uiop:read-file-lines (at-root "examples/figures/widgets.txt")))))

(defun figure-specs (id anchor)
  (cddr (find-if (lambda (row)
                   (and (equal (first row) id) (equal (second row) anchor)))
                 *figures*)))

(defun check-figures (pages)
  (dolist (group *figures*)
    (let ((page (find (first group) pages :key #'page-id :test #'equal)))
      (when (and page (not (page-has-anchor-p page (second group))))
        (error "Figure needs anchor ~A#~A" (first group) (second group))))))

(defun bundled-files (pages)
  (let ((names (remove-duplicates
                (loop for page in pages append (examples-for (page-id page))) :test #'equal)))
    (map 'vector (lambda (name)
                   (list :name name
                         :text (uiop:read-file-string (at-root (concatenate 'string "examples/" name))
                                                      :external-format :utf-8)))
         names)))

(defun embed-figures (out)
  ;; Captures are fixed PNGs. Keep binaries out of the interchange JSON.
  (let ((seen nil))
    (write-line "<template id=\"captures\">" out)
    (dolist (group *figures*)
      (dolist (row (cddr group))
        (let ((name (first row)))
          (unless (member name seen :test #'equal)
            (push name seen)
            (let* ((path (at-root (format nil "examples/figures/~A.png" name)))
                   (encoded (uiop:run-program (list "base64" (namestring path)) :output :string)))
              (format out "<img data-name=\"~A\" alt=\"\" src=\"data:image/png;base64,~A\">~%"
                      name (remove #\Newline (remove #\Return encoded))))))))
    (write-line "</template>" out)))

(defun source-url (record revision)
  ;; Paths are tracked Generix files obtained from the checked registry.
  (let ((source (getf record :source)))
    (when (and source (starts-with "generix/" source)
               (= 40 (length revision)) (every (lambda (c) (digit-char-p c 16)) revision)
               (every (lambda (c) (or (alphanumericp c) (find c "/._-"))) source))
      (format nil "https://github.com/cl-LILAC/generix/blob/~a/~a~@[#L~D~]"
              revision (subseq source 8) (getf record :source-line)))))

(defun md-anchor (id &optional anchor)
  (format nil "chapter-~A~@[-~A~]" id anchor))

(defun md-reference (ref index revision out)
  (let* ((kind (getf ref :kind)) (target (getf ref :target))
         (record (resolve-reference index kind target))
         (label (or (getf ref :label) (getf record :label) target)))
    (cond
      ((equal kind "anchor"))
      ((equal kind "link")
       (format out "[~A](#~A)" label (md-anchor (getf record :page) (getf record :anchor))))
      (t
       (let ((url (source-url record revision))
             (show (if (and (not (getf ref :label)) (not (equal "app" kind)))
                       (format nil "`~A`" label) label)))
         (if url (format out "[~A](~A)" show url) (write-string show out)))))))

(defun write-images (id anchor seen out)
  (dolist (fig (figure-specs id anchor))
    (destructuring-bind (name title caption) fig
      (unless (gethash name seen)
        (setf (gethash name seen) t)
        (format out "~%![~A](../examples/figures/~A.png)~%~%*~A. ~A*~%" caption name title caption)))))

(defun write-widget-links (widgets revision out)
  (let ((entries (remove-duplicates (coerce widgets 'list) :key (lambda (w) (getf w :id))
                                    :test #'equal :from-end t)))
    (format out "~%Open the Lisp that creates each control in this window.~%~%")
    (format out "| Widget ID | Class in the capture |~%| --- | --- |~%")
    (dolist (widget entries)
      (let ((url (source-url widget revision)) (id (getf widget :id)))
        (format out "| ~A | `~A` |~%"
                (if url (format nil "[`:~A`](~A)" id url) (format nil "`:~A`" id))
                (getf widget :class))))))

(defun write-chapter (page number index revision widgets seen out)
  (let ((id (page-id page)))
    (format out "~%---~%~%<a id=\"~A\"></a>~%~%## ~2,'0D · ~A~%~%"
            (md-anchor id) number (field page "title"))
    (when (examples-for id)
      (format out "~{[`~A`](../examples/~A)~^ · ~}~%~%"
              (loop for file in (examples-for id) append (list file file))))
    (dolist (line (member-if-not (lambda (line)
                                   (or (eq (getf line :kind) :blank)
                                       (starts-with "# " (getf line :text))))
                                 (getf page :lines)))
      (let* ((text (getf line :text))
             (heading (eq (getf line :kind) :heading))
             (anchors (loop for r in (getf page :refs)
                            when (and (= (getf line :line) (getf r :line))
                                      (equal "anchor" (getf r :kind)))
                              collect (getf r :target))))
        (dolist (a anchors)
          (format out "<a id=\"~A\"></a>~%~%" (md-anchor id a)))
        (cond
          ((eq (getf line :kind) :fence)
           (write-line (subseq text 0 (position #\Space text)) out))
          (t
           (when heading (write-char #\# out))
           (let ((body (with-output-to-string (s)
                         (map-inline (lambda (part ref)
                                       (if ref (md-reference ref index revision s)
                                           (write-string part s)))
                                     page line))))
             (write-line (if anchors (string-right-trim " " body) body) out))))
        (dolist (a anchors)
          (write-images id a seen out)
          (when (and (equal id "studio-anatomy") (equal a "decks"))
            (format out "~%Compare [LAB](../examples/figures/studio.png), [MAKE](../examples/figures/palette.png) and [HACK](../examples/figures/code.png) with the game paused on the same frame.~%"))
          (when (and (equal id "studio-anatomy") (equal a "controls"))
            (write-widget-links widgets revision out)))))
    (format out "~%[Back to contents](#contents)~%")))

(defun write-book (pages index snapshot widgets)
  "Produce a GitHub edition next to the offline edition, from the same checked pages."
  (let ((revision (getf (getf snapshot :sources) :generix))
        (seen (make-hash-table :test 'equal)))
    (write-atomically (at-root "build/CHROMA.md")
      (lambda (out)
        (format out "<!-- Generated from pages/ by make preview. Edit the chapter sources. -->~%~%")
        (format out "# Inside CHROMA Studio~%~%")
        (format out "Generix Handbook · Draft · Generix `~A`~%~%" (subseq (or revision "unknown") 0 7))
        (format out "Start with a slime, build a cartridge, then find out what happens when two windows edit different games. ")
        (format out "Each chapter begins at the controls. **Under the hood** follows the Lisp. **System design** asks where the behavior belongs.~%~%")
        (format out "[Download the searchable offline edition](https://github.com/cl-LILAC/generix-handbook/raw/refs/heads/main/examples/chroma.html) · [Setup and verification](../README.md)~%~%## Contents~%~%")
        (loop for p in pages for i from 1 do
          (format out "~D. [~A](#~A) — ~A~%" i (field p "title")
                  (md-anchor (page-id p)) (field p "precis")))
        (loop for p in pages for i from 1 do (write-chapter p i index revision widgets seen out))))))
