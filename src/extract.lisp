;;;; Loaded only in the Generix image. Never serialize descriptors, handlers,
;;;; live setting values or the path of the checkout.
(in-package #:generix-handbook)

(defun registry-summary (doc)
  ;; A hard-wrapped first line often ends halfway through an argument list.
  (let* ((words (remove "" (uiop:split-string (or doc "")
                                             :separator '(#\Space #\Tab #\Return #\Newline #\Page))
                        :test #'equal))
         (text (format nil "~{~A~^ ~}" words))
         (end (loop for word in words
                    for stop = (length word) then (+ stop 1 (length word))
                    when (and (find (char word (1- (length word))) ".!?")
                              (not (member word '("e.g." "i.e." "etc.") :test #'string-equal)))
                      return stop))
         (summary (cond ((and end (<= end 320)) (subseq text 0 end))
                        ((<= (length text) 320) text)
                        (t (let ((space (position #\Space text :from-end t :end 319)))
                             (if space (concatenate 'string (subseq text 0 space) "…") ""))))))
    (if (some (lambda (prefix) (search prefix summary :test #'char-equal))
              '("/home/" "/Users/" "/root/" "/tmp/" "/run/user/" "~/" "file://" "\\Users\\"))
        "" summary)))

(defun registry-record (kind name label source doc &optional owner line)
  (append (list :kind kind :name (string-downcase name) :label label
                :source source :doc (registry-summary doc))
          (when owner (list :owner (string-downcase owner)))
          (when line (list :source-line line))))

;; Scoped to a single extraction. Index declarations once per file with Lisp
;; Intel's lexical scanner, which skips comments and strings without READ.
(defvar *declaration-cache* nil)

(defun declaration-word (text position &key wrapped tool)
  (multiple-value-bind (kind start end) (generix.lisp-intel::next-token text position)
    (cond ((and wrapped (eq kind :open)) (declaration-word text end))
          ;; A literal tool name can locate an anonymous handler. Accept a
          ;; plain ASCII identifier only. No evaluation of source strings.
          ((and tool (eq kind :literal) (> (- end start) 2)
                (char= (char text start) #\") (char= (char text (1- end)) #\")
                (loop for i from (1+ start) below (1- end)
                      always (find (char text i) "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ_0123456789-")))
           (values (string-upcase (subseq text (1+ start) (1- end))) end))
          ((eq kind :symbol)
           (let ((colon (position #\: text :start start :end end :from-end t)))
             (values (string-upcase (subseq text (if colon (1+ colon) start) end))
                     end))))))

(defun index-declarations (text)
  ;; Keep both ends of leading trivia. SBCL can point to the end of the
  ;; previous form, several comment lines before the opening parenthesis.
  (let ((names (make-hash-table :test #'equal)) (pending nil)
        (depth 0) (pos 0) (previous nil) (protocol nil) (line 1) (counted 0)
        (has-registrar (search "REGISTER-WORKBENCH-MCP-TOOL" text :test #'char-equal))
        (indirect-tool nil))
    (loop
      (multiple-value-bind (kind start end) (generix.lisp-intel::next-token text pos)
        (unless kind (return))
        ;; In a character literal the backslash and vertical bar are
        ;; characters themselves. The symbol scanner can consume the
        ;; following parenthesis as an escape or part of a quoted name.
        (when (and (eq kind :literal) (char= (char text start) #\#)
                   (< (+ start 2) (length text))
                   (member (char text (+ start 2)) '(#\\ #\|)))
          (setf end (+ start 3)))
        (case kind
          ((:open :vector)
           (when (zerop depth) (setf protocol nil indirect-tool nil))
           (when (eq kind :open)
             (multiple-value-bind (op after) (declaration-word text end)
               ;; Optional apps can look up the Workbench registrar at load time.
               ;; Match a local binding and its FUNCALL in the same top-level
               ;; form. No package lookup or execution of the inspected code.
               (when (and has-registrar op (plusp depth) (not indirect-tool))
                 (multiple-value-bind (binding lookup-start lookup-end)
                     (generix.lisp-intel::next-token text after)
                   (declare (ignore lookup-start))
                   (when (eq binding :open)
                     (multiple-value-bind (lookup name-pos) (declaration-word text lookup-end)
                       (when (and (equal lookup "FIND-SYMBOL")
                                  (equal (declaration-word text name-pos :tool t)
                                         "REGISTER-WORKBENCH-MCP-TOOL"))
                         (setf indirect-tool op))))))
               (when (and indirect-tool (equal op "FUNCALL"))
                 (multiple-value-bind (target next) (declaration-word text after)
                   (when (equal target indirect-tool)
                     (setf op "REGISTER-WORKBENCH-MCP-TOOL" after next))))
               (when (and op (or (and (zerop depth) (not (eq previous :prefix))
                                      (uiop:string-prefix-p "DEF" op))
                                 (and protocol (= depth 1) (equal op "GENERIC"))
                                 ;; Some optional commands are installed by
                                 ;; EVAL from a template when their app loads.
                                 (and (plusp depth) (equal op "DEFINE-COMMAND"))
                                 (member op '("REGISTER-BUS-TOOL" "MERGE-TOOL" "REGISTER-WORKBENCH-MCP-TOOL") :test #'equal)
                                 ;; Modes and tour lessons are registered by calls
                                 ;; inside an installer, sometimes in another app.
                                 (equal op "DEFINE-WORKBENCH-MODE")
                                 (equal op "CARD")))
                 (setf protocol (or protocol (equal op "DEFINE-PROTOCOL")))
                 (multiple-value-bind (name name-end)
                     (declaration-word text after :wrapped (equal op "DEFSTRUCT")
                                      :tool (member op '("REGISTER-BUS-TOOL" "MERGE-TOOL"
                                                         "REGISTER-WORKBENCH-MCP-TOOL")
                                                    :test #'equal))
                   (when name
                     ;; Extensions may place the quoted public name on
                     ;; the line following the registration call.
                     (let ((position (if (equal op "REGISTER-WORKBENCH-MCP-TOOL") name-end start)))
                       (incf line (count #\Newline text :start counted :end position))
                       (setf counted position))
                     (push (cons depth line) pending)
                     (when (equal op "DEFSTRUCT")
                       (push (list name pos start line) (gethash :structures names)))
                     (push (list op pos start line) (gethash name names)))))))
           (incf depth))
          (:close
           (decf depth)
           ;; A GENERIC may be nested inside DEFINE-PROTOCOL. Track the
           ;; closing line of both, without mistaking every list for a form.
           (when (and pending (= (caar pending) depth))
             (incf line (count #\Newline text :start counted :end start))
             (setf counted start
                   (gethash (cdr (pop pending)) names) line))))
        (setf previous kind pos end)))
    names))

(defun structure-accessor-line (symbol offset index)
  "Link a default DEFSTRUCT reader to the form that generated it.
The compiler must point to that exact form. A shared name prefix or a
reference in the file is insufficient. Leave custom prefixes unlocated."
  (when (and offset (symbolp symbol) (symbol-package symbol))
    (loop for (name lower upper line) in (gethash :structures index)
          when (<= lower offset upper) do
            (let* ((type (find-symbol name (symbol-package symbol)))
                   (class (and type (find-class type nil))))
              (when (and (typep class 'structure-class)
                         (loop for slot in (sb-mop:class-direct-slots class)
                               thereis (equal (symbol-name symbol)
                                              (concatenate 'string name "-"
                                               (symbol-name (sb-mop:slot-definition-name slot))))))
                (return line))))))

(defun declaration-line (root source name kind &optional location)
  (when (and source (uiop:string-suffix-p source ".lisp"))
    (let* ((index (or (gethash source *declaration-cache*)
                      (setf (gethash source *declaration-cache*)
                            (handler-case
                                (index-declarations
                                 (uiop:read-file-string
                                  (merge-pathnames (subseq source (length "generix/")) root)
                                  :external-format :utf-8))
                              (file-error () (make-hash-table))))))
           (heads (case kind
                    (:macro '("DEFMACRO"))
                    (:function '("DEFUN" "DEFINE-COMMAND" "DEFINE-ORDER-COMMAND"))
                    (:generic-function '("DEFGENERIC" "GENERIC"))
                    (:class '("DEFCLASS" "DEFSTRUCT" "DEFINE-CONDITION"))
                    (:structure '("DEFSTRUCT"))
                    (:condition '("DEFINE-CONDITION"))
                    (:type '("DEFTYPE"))
                    (:variable '("DEFVAR" "DEFPARAMETER"))
                    (:constant '("DEFCONSTANT"))
                    (:command '("DEFINE-COMMAND" "DEFINE-ORDER-COMMAND"))
                    (:tool '("REGISTER-BUS-TOOL" "MERGE-TOOL" "REGISTER-WORKBENCH-MCP-TOOL"))
                    (:presentation '("DEFINE-PRESENTATION-TYPE" "DEFINE-BUS-RECORD"
                                     "DEFINE-RESOURCE" "DEFINE-HANDLE"))
                    (:mode '("DEFINE-WORKBENCH-MODE"))
                    (:tour '("CARD"))
                    (:application '("DEFINE-APPLICATION"))
                    (:setting '("DEFINE-SETTING"))
                    (:protocol '("DEFINE-PROTOCOL"))))
           (hits (loop for entry in (gethash (string-upcase name) index)
                       when (member (first entry) heads :test #'equal) collect entry))
           (offset (when location (sb-introspect:definition-source-character-offset location)))
           (exact (and offset (find-if (lambda (entry) (<= (second entry) offset (third entry))) hits))))
      ;; A fallback needs a unique declaration of the right kind and name.
      (or (fourth exact)
          (and (eq kind :function) (structure-accessor-line name offset index))
          (and (null (rest hits)) (fourth (first hits)))))))

(defun registry-source (root path)
  (when path
    ;; Registrations made by EVAL at load time can point into ASDF's
    ;; mirrored FASL cache. Use a source only when it exists in this tree.
    (let* ((fasl (equal "fasl" (pathname-type path)))
           (name (namestring (if fasl (make-pathname :type "lisp" :defaults path) path)))
           (start (if fasl (search root name :from-end t)
                      (and (uiop:string-prefix-p root name) 0))))
      (when (and start (or (not fasl) (probe-file (subseq name start))))
        (concatenate 'string "generix/" (subseq name (+ start (length root))))))))

(defun registry-owner (symbol)
  (package-name (symbol-package symbol)))

(defun definition-record (root symbol)
  ;; Prefer the declaration over its methods.
  (loop for kind in '(:macro :function :generic-function :class :structure
                      :condition :type :variable :constant :symbol-macro
                      :compiler-macro :setf-expander :method-combination)
        for sources = (sb-introspect:find-definition-sources-by-name symbol kind)
        for location = (find-if (lambda (entry)
                                  (registry-source root (sb-introspect:definition-source-pathname entry)))
                                sources)
        for source = (when location
                       (registry-source root (sb-introspect:definition-source-pathname location)))
        when source
          return (registry-record
                  "sym" symbol (string-downcase symbol) source
                  (case kind
                    ((:macro :function :generic-function) (documentation symbol 'function))
                    ((:variable :constant) (documentation symbol 'variable))
                    ((:type :class :structure :condition) (documentation symbol 'type)))
                  (registry-owner symbol) (declaration-line root source symbol kind location))))

(defun registry-symbols (root)
  (let ((records nil))
    (flet ((collect-owned (symbol package)
             (when (eq package (symbol-package symbol))
               (let ((record (definition-record root symbol)))
                 (when record (push record records))))))
      (dolist (package (list-all-packages))
        (cond ((uiop:string-prefix-p "GENERIX." (package-name package))
               (do-symbols (symbol package) (collect-owned symbol package)))
              ;; GX is outside GENERIX.*. Index only its public scripting API.
              ((eq package (find-package :generix-user))
               (do-external-symbols (symbol package) (collect-owned symbol package))))))
    ;; DEFINE-PROTOCOL registers a descriptor, but only defines its operations.
    (dolist (protocol (generix.protocol:list-protocols))
      (let ((name (generix.protocol:protocol-name protocol))
            (source (registry-source root (generix.protocol:protocol-source-location protocol))))
        (push (registry-record "sym" name (string-downcase name) source
                               (generix.protocol:protocol-documentation protocol)
                               (registry-owner name) (declaration-line root source name :protocol))
              records)))
    records))

(defun registry-key-name (command argument)
  (if argument
      (format nil "~(~A ~A~A~)" command (if (keywordp argument) ":" "") argument)
      (string-downcase command)))

(defun registry-keys (bindings descriptor source line)
  (let* ((command (generix.protocol:command-name descriptor))
         (hint (generix.protocol:command-keybinding-hint descriptor))
         (preferred (when hint (substitute #\+ #\- hint)))
         (by-argument (make-hash-table :test 'equal)))
    ;; Each command has a row for NIL, even if it only has argument bindings.
    (setf (gethash nil by-argument) nil)
    (maphash (lambda (key binding)
               (when (eq command (car binding))
                 (push (generix.protocol:format-key-chord (car key) (cdr key))
                       (gethash (cdr binding) by-argument))))
             bindings)
    (loop for arg being the hash-keys of by-argument using (hash-value chords)
          for ordered = (sort chords #'string<)
          for first = (and preferred (find preferred ordered :test #'string-equal))
          for ranked = (if first (cons first (remove first ordered :count 1)) ordered)
          collect (append (registry-record "key" (registry-key-name command arg)
                                           (or (car ranked) "UNBOUND") source
                                           (generix.protocol:command-documentation descriptor)
                                           (registry-owner command) line)
                          (list :chords ranked
                                :call (if (stringp arg)
                                          (format nil "~(~a~) ~s" command arg)
                                          (registry-key-name command arg)))))))

(defun mcp-record (root name server doc handler fallback)
  (let* ((location (and (functionp handler) (sb-introspect:find-definition-source handler)))
         (source (when location
                   (registry-source root (sb-introspect:definition-source-pathname location))))
         (fn (when source (nth-value 2 (function-lambda-expression handler)))))
    ;; A Bus handler may serve more than one name. The registration gives
    ;; the public name, schema and handler together, even for a lambda.
    (registry-record "mcp" name name (or source fallback) doc server
                     (or (declaration-line root (or source fallback) name :tool)
                         (when (and fn (symbolp fn))
                           (declaration-line root source fn :function location))))))

(defun registry-mcp (root)
  ;; Match tools/call dispatch order. Built-ins name their functions
  ;; and extension registrations generally store function objects.
  (let ((records nil))
    (flet ((catalog (tools server builtins extensions source)
             (map nil (lambda (tool)
                        (let* ((name (gethash "name" tool))
                               (entry (assoc name builtins :test #'equal))
                               (target (if entry (cdr entry)
                                           (cddr (assoc name extensions :test #'equal))))
                               (handler (if (and (symbolp target) (fboundp target))
                                            (symbol-function target) target)))
                          (push (mcp-record root name server (gethash "description" tool) handler source)
                                records)))
                  tools)))
      (catalog (generix.gbc-studio::gbc-mcp-tool-definitions)
               generix.gbc-studio::*%mcp-server-name*
               generix.gbc-studio::*%mcp-tool-dispatch*
               generix.gbc-studio::*%extra-mcp-tools*
               "generix/apps/gbc-studio/mcp-server.lisp")
      (catalog (generix.workbench:list-workbench-mcp-tools)
               generix.workbench::*%wb-mcp-server-name*
               generix.workbench::*%wb-mcp-tool-dispatch*
               generix.workbench::*%wb-extra-mcp-tools*
               "generix/apps/workbench/workbench-mcp.lisp"))
    ;; The merge queue has its own headless server. Read the exported
    ;; descriptors without opening a queue or scanning a checkout.
    (let* ((source "generix/apps/merge-train/merge-train.lisp")
           (lines (uiop:read-file-lines (merge-pathnames (subseq source 8) root))))
      (loop for tool across generix.merge-train::*merge-mcp-tools*
            for name = (gethash "name" tool)
            for marker = (format nil "j:json-object ~S ~S" "name" name)
            for line = (position-if (lambda (s) (search marker s)) lines)
            do (unless line (error "Missing merge tool declaration ~A" name))
               (push (registry-record "mcp" name name source (gethash "description" tool)
                                      "generix-merge-train" (1+ line)) records)))
    (dolist (tool (generix.agent-bus:list-bus-tools))
      (let ((name (generix.agent-bus:bus-tool-name tool)))
        (unless (eq tool (gethash name generix.agent-bus::*federated-tools*))
          (push (mcp-record root name "generix" (generix.agent-bus:bus-tool-description tool)
                            (generix.agent-bus:bus-tool-handler tool) "generix/apps/agent-bus/bus.lisp")
                records))))
    records))

(defun workbench-mode-sources (root)
  ;; Consult the registry for the installed modes and the app sources for
  ;; their registration calls. Do not attribute every extension to the host.
  (let ((names (uiop:split-string
                (git-output root "ls-files" "-z" "--" "apps/*.lisp") :separator '(#\Nul))))
    (loop for name in names
          when (and (plusp (length name))
                    (probe-file (merge-pathnames name root))
                    (search "define-workbench-mode"
                            (uiop:read-file-string (merge-pathnames name root)
                                                   :external-format :utf-8)
                            :test #'char-equal))
            collect (concatenate 'string "generix/" name))))

(defun mode-record (root sources mode)
  (let* ((name (generix.workbench::extension-id mode))
         (chord (generix.workbench::extension-key-chord mode))
         (matches (loop for source in sources for n = (declaration-line root source name :mode)
                        when n collect (cons source n))))
    (unless (= (length matches) 1)
      (error "Expected one registration for Workbench mode ~A, found ~S." name matches))
    (append (registry-record "mode" name (generix.workbench::extension-label mode)
                             (caar matches) (generix.workbench::extension-description mode)
                             nil (cdar matches))
            (list :chords (when chord (list chord))))))

(defun declaration-type (value)
  ;; Type specifications and lambda-list names are declaration syntax.
  ;; A descriptor, handler or arbitrary object is never printed into a book.
  (typecase value
    (symbol (concatenate 'string (if (keywordp value) ":" "") (string-downcase value)))
    (integer (write-to-string value :base 10 :radix nil))
    (cons (format nil "(~{~A~^ ~})" (mapcar #'declaration-type value)))
    (t "…")))

(defun stock-setting (setting)
  ;; Restrict publication to simple, non-personal *defaults*. Settings also
  ;; include secrets, user-specific directories, functions and path lists.
  (let ((name (generix.protocol:setting-name setting))
        (value (generix.protocol:setting-default-value setting)))
    (cond ((or (eq name :lock-passphrase)
               (and (fboundp 'generix.protocol::sensitive-setting-p)
                    (generix.protocol::sensitive-setting-p name)))
           "withheld")
          ((or (integerp value) (keywordp value) (member value '(t nil)))
           (declaration-type value))
          ((equal value "") "empty string")
          ((and (eq name :terminal-command) (equal value "alacritty")) "alacritty")
          (t "see declaration"))))

(defun protocol-records (root)
  (let ((rows nil))
    (dolist (descriptor (generix.protocol:list-protocols))
      (let* ((name (generix.protocol:protocol-name descriptor))
             (source (registry-source root (generix.protocol:protocol-source-location descriptor)))
             (operations (loop for operation in (generix.protocol:protocol-operations descriptor)
                               collect (declaration-type (getf operation :name)))))
        (push (append (registry-record "protocol" name (string-downcase name) source
                                       (generix.protocol:protocol-documentation descriptor)
                                       (registry-owner name) (declaration-line root source name :protocol))
                      (list :operations operations))
              rows)))
    (dolist (descriptor (generix.protocol:list-presentation-types))
      (let* ((name (generix.protocol:presentation-type-name descriptor))
             (source (registry-source root (generix.protocol:presentation-type-source-location descriptor))))
        (push (append (registry-record "presentation" name (string-downcase name) source
                                       (generix.protocol:presentation-type-documentation descriptor)
                                       (registry-owner name) (declaration-line root source name :presentation))
                      (list :parent (declaration-type
                                     (generix.protocol:presentation-type-supertype descriptor))))
              rows)))
    rows))

(defun extract-records (generix-root)
  "Return portable Handbook records for a freshly loaded Generix checkout."
  (let* ((*declaration-cache* (make-hash-table :test #'equal))
         (root (namestring (truename (uiop:ensure-directory-pathname generix-root))))
         (bindings (generix.protocol:keymap-default-bindings
                    (generix.protocol:find-keymap :global-wm)))
         (records (nconc (registry-mcp root) (protocol-records root) (registry-symbols root))))
    (dolist (cmd (generix.protocol:list-commands))
      (let* ((name (generix.protocol:command-name cmd))
             (source (registry-source root (generix.protocol:command-source-location cmd)))
             (line (or (declaration-line root source name :command)
                       ;; A function may be registered explicitly as a command.
                       (and (fboundp name) (eq (generix.protocol:command-function cmd) (fdefinition name))
                            (declaration-line root source name :function)))))
        (push (append (registry-record "cmd" name (string-downcase name) source
                                       (generix.protocol:command-documentation cmd) (registry-owner name) line)
                      (list :arguments
                            (loop for arg in (generix.protocol:command-arg-specs cmd)
                                  collect (declaration-type (getf arg :type)))))
              records)
        (setf records (nconc (registry-keys bindings cmd source line) records))))
    (dolist (setting (generix.protocol:list-settings))
      (let ((name (generix.protocol:setting-name setting))
            (source (registry-source root (generix.protocol:setting-source-location setting))))
        (push (append (registry-record "setting" name (string-downcase name) source
                                       (generix.protocol:setting-documentation setting)
                                       nil (declaration-line root source name :setting))
                      (list :type (declaration-type (generix.protocol:setting-value-type setting))
                            :default (stock-setting setting)))
              records)))
    (dolist (app (generix.protocol:list-applications))
      (let ((name (generix.protocol:application-name app))
            (source (registry-source root (generix.protocol:application-source-location app))))
        (push (append (registry-record "app" name (generix.protocol:application-title app) source
                                       (generix.protocol:application-documentation app)
                                       nil (declaration-line root source name :application))
                      (list :activity (declaration-type (generix.protocol:application-default-activity app))))
              records)))
    (let ((source "generix/apps/workbench/workbench-tour.lisp"))
      (dolist (card (generix.workbench-tour:tour-cards))
        (let ((id (generix.workbench-tour:card-id card)))
          (push (registry-record "tour" id (generix.workbench-tour:card-title card)
                                 source (generix.workbench-tour:card-prompt card)
                                 nil (declaration-line root source id :tour))
                records))))
    (let ((sources (workbench-mode-sources root)))
      (dolist (mode (generix.workbench:list-workbench-modes))
        (push (mode-record root sources mode) records)))
    (mapcar (lambda (record)
              (let* ((table (gethash (getf record :source) *declaration-cache*))
                     (line (getf record :source-line))
                     (end (and table line (gethash line table))))
                (if end (list* :source-end end record) record)))
            records)))
