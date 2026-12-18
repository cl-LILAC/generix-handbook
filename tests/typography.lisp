(in-package #:generix-handbook)

(defun typography-face (name)
  (let* ((root (repo-dir "GENERIX_FONT_DIR" "../generix-font/"))
         (file (format nil "GenerixCADR~A-Regular.ttf" name)))
    (or (loop for prefix in '("dist/TTF/" "TTF/" "")
              thereis (probe-file (merge-pathnames (concatenate 'string prefix file) root)))
        (error "Missing ~A. Set GENERIX_FONT_DIR to the generix-font checkout." file))))

(defun typography-paint (scale text font &optional clip)
  "Measure and paint the same run on a transparent buffer. Count nonempty pixels."
  (let ((canvas (generix.canvas:make-rgba-canvas 200 40 :scale-fp scale)))
    (unwind-protect
         (let* ((width (generix.canvas:canvas-pixel-width canvas))
                (height (generix.canvas:canvas-pixel-height canvas))
                (sap (generix.canvas:canvas-sap canvas))
                (measured (generix.canvas:canvas-measure-text canvas text :font font)))
           (generix.canvas:canvas-clear canvas 0)
           (let ((advance (generix.canvas:with-canvas-clip (canvas 0 0 (or clip 200) 40)
                            (generix.canvas:canvas-draw-text canvas text 0 0 #xffffffff :font font))))
             (assert (= measured advance))
             (values advance
                     (loop for p below (* width height)
                           count (plusp (sb-sys:sap-ref-32 sap (* p 4)))))))
      (generix.canvas:destroy-rgba-canvas canvas))))

(defun call-with-solo-font (height width descent fn)
  "Create a bitmap font containing one letter, M. The advance of M sets the cell width."
  (ensure-directories-exist (at-root "build/"))
  (uiop:with-temporary-file (:directory (at-root "build/") :type "bdf" :pathname path :stream out)
    (format out "STARTFONT 2.1
FONT -Handbook-Solo-Medium-R-Normal--~D-~D-72-72-C-~D-ISO10646-1
SIZE ~D 72 72
FONTBOUNDINGBOX 5 ~D 0 ~D
STARTPROPERTIES 5
FONT_ASCENT ~D
FONT_DESCENT ~D
PIXEL_SIZE ~D
CHARSET_REGISTRY \"ISO10646\"
CHARSET_ENCODING \"1\"
ENDPROPERTIES
CHARS 1
STARTCHAR M
ENCODING 77
SWIDTH 1000 0
DWIDTH ~D 0
BBX 5 7 0 0
BITMAP
88
D8
A8
88
88
88
88
ENDCHAR
ENDFONT
" height (* height 10) (* width 10) height height (- descent)
      (- height descent) descent height width)
    (finish-output out)
    (let ((face (generix.canvas::%open-ft-checked (namestring path) height)))
      (assert face () "FreeType must support the BDF bitmap font format for this test.")
      (unwind-protect (funcall fn face)
        (generix.canvas::%ft-close face)))))

(defun typography-fallback (mono-path)
  (call-with-solo-font
   13 6 2
   (lambda (face)
     (flet ((has (cp) (generix.canvas::%ft-has-glyph face cp)))
       (assert (= 1 (has #x4d) (has #x3bb) (has #xe9)))
       (assert (zerop (has #xf1)))
       (assert (= 6 (generix.canvas::%ft-measure face "é")))
       (assert (plusp (generix.canvas::%ft-add-fallback face mono-path)))
       (assert (= 1 (has #xf1) (has #xe9)))
       (assert (= 7 (generix.canvas::%ft-measure face "é")))
       (format t "~&Solo M, lambda, e-acute, n-tilde: 1 1 1 0. With CADR Mono: 1 1 1 1. E-acute advance 6 -> 7.~%")))))

(defun typography-strikes ()
  (call-with-solo-font
   8 8 0
   (lambda (face)
     (let ((generix.canvas::*font-regular* face)
           (canvas (generix.canvas:make-rgba-canvas 8 8)))
       (unwind-protect
            (loop for strike across *fallback-strikes*
                  for text = (getf strike :char)
                  for rows = (getf strike :rows) do
              (assert (= 8 (length rows)))
              (assert (= 1 (generix.canvas::%ft-has-glyph face (char-code (char text 0)))))
              (generix.canvas:canvas-clear canvas 0)
              (assert (= 8 (generix.canvas:canvas-draw-text canvas text 0 0 #xffffffff)))
              (loop for y below 8 for mask across rows do
                (loop for x below 8 for offset = (* 4 (+ x (* y 8))) do
                  (assert (eq (logbitp (- 7 x) mask)
                              (plusp (sb-sys:sap-ref-32 (generix.canvas:canvas-sap canvas) offset)))
                          () "Unexpected pixel in ~A at (~D, ~D)" text x y))))
         (generix.canvas:destroy-rgba-canvas canvas))))))

(defun run-typography-tests ()
  "Use the built Generix shim in a test process. No Fontconfig or live display."
  (unless (generix.canvas:load-font-library (merge-pathnames "build/libgenerix_font.so" *generix*))
    (error "Set GENERIX_DIR to a Generix checkout with the font target built (make font)."))
  ;; Private regular faces, no system font discovery and no inherited cache entries.
  (let* ((generix.canvas::*mono-font-path* (namestring (typography-face "Mono")))
         (generix.canvas::*ui-font-path* (namestring (typography-face "UI")))
         (generix.canvas::*font-regular* nil)
         (generix.canvas::*font-ui-regular* nil)
         (generix.canvas:*ui-font-size* 13)
         (generix.canvas:*ui-font-use-mono-p* nil)
         (generix.canvas::*font-fallbacks* nil)
         (generix.canvas::*scaled-fonts* (make-hash-table :test #'eql))
         (generix.canvas::*font-cells-available* :unknown)
         (generix.canvas::*font-metrics-available* :unknown)
         (generix.canvas::*font-fallback-available* :unknown))
    (unwind-protect
         (progn
           (setf generix.canvas::*font-regular*
                 (generix.canvas::%open-ft-checked generix.canvas::*mono-font-path* 13)
                 generix.canvas::*font-ui-regular*
                 (generix.canvas::%open-ft-checked generix.canvas::*ui-font-path* 13))
           (assert (and generix.canvas::*font-regular* generix.canvas::*font-ui-regular*
                        (generix.canvas::%font-cells-available-p)
                        (generix.canvas::%font-metrics-available-p)
                        (generix.canvas::%unicode-font-available-p)))
           (dolist (font '(:mono :ui))
             (flet ((width (text) (generix.canvas:measure-text text :font font)))
               (let* ((small (width "iiii"))
                      (large (width "WWWW"))
                      (label (make-instance 'generix.ui:ui-label :text "WWWW" :font font))
                      (requested (generix.ui:ui-measure label 200 40)))
                 (assert (= requested (+ 12 large)))
                 (assert (if (eq font :mono) (= small large) (< small large)))
                 (assert (= (width "->") (+ (width "-") (width ">"))))
                 (format t "~&~A metrics ~S   iiii ~D   WWWW ~D   label ~D~%" font
                         (multiple-value-list (generix.canvas:font-metrics :font font))
                         small large requested)
                 (dolist (scale '(65536 131072))
                   (multiple-value-bind (advance ink) (typography-paint scale "WWWW" font)
                     (multiple-value-bind (short visible) (typography-paint scale "WWWW" font 12)
                       (assert (and (= short advance) (< 0 visible ink)))
                       (when (= scale 65536) (assert (= advance large)))
                       (format t "~A ~Dx advance ~D ink ~D -> ~D at 12 logical pixels~%"
                               font (truncate scale 65536) advance ink visible)))))))
           (let ((mono generix.canvas::*font-regular*))
             (dolist (cp '(#x20 #x3bb #x10ffff))
               (let ((found (generix.canvas::%ft-has-glyph mono cp)))
                 (multiple-value-bind (advance ink) (typography-paint 65536 (string (code-char cp)) :mono)
                   (format t "~&U+~4,'0X covered ~D advance ~D ink ~D~%" cp found advance ink)
                   (assert (= found (if (= cp #x10ffff) 0 1)))
                   (assert (and (plusp advance) (if (= cp #x20) (zerop ink) (plusp ink))))))))
           (typography-fallback generix.canvas::*mono-font-path*)
           (typography-strikes)
           (format t "~&[PASS] CADR widths, label size, scaling, clipping and substitution.~%")
           t)
      (dolist (f (list generix.canvas::*font-regular* generix.canvas::*font-ui-regular*))
        (when f (generix.canvas::%ft-close f)))
      (maphash (lambda (key f) (declare (ignore key)) (generix.canvas::%ft-close f))
               generix.canvas::*scaled-fonts*))))
