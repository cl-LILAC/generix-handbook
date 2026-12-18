;;;; Loaded only in the Generix image. Never serialize descriptors, handlers,
;;;; live setting values or the path of the checkout.
(in-package #:generix-handbook)

(defun registry-record (kind name label source doc &optional owner)
  (append (list :kind kind :name (string-downcase name) :label label
                :source source :doc (if doc (subseq doc 0 (position #\Newline doc)) ""))
          (when owner (list :owner (string-downcase owner)))))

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
  ;; Same source database as Lisp Intel, without opening each source file
  ;; to compute character offsets. Prefer the declaration over its methods.
  (loop for kind in '(:macro :function :generic-function :class :structure
                      :condition :type :variable :constant :symbol-macro
                      :compiler-macro :setf-expander :method-combination)
        for sources = (sb-introspect:find-definition-sources-by-name symbol kind)
        for source = (loop for location in sources
                           thereis (registry-source root
                                     (sb-introspect:definition-source-pathname location)))
        when source
          return (registry-record
                  "sym" symbol (string-downcase symbol) source
                  (case kind
                    ((:macro :function :generic-function) (documentation symbol 'function))
                    ((:variable :constant) (documentation symbol 'variable))
                    ((:type :class :structure :condition) (documentation symbol 'type)))
                  (registry-owner symbol))))

(defun registry-symbols (root)
  (let ((records nil))
    (dolist (package (list-all-packages))
      (when (uiop:string-prefix-p "GENERIX." (package-name package))
        (do-symbols (symbol package)
          (when (eq package (symbol-package symbol))
            (let ((record (definition-record root symbol)))
              (when record (push record records)))))))
    ;; DEFINE-PROTOCOL registers a descriptor, but only defines its operations.
    (dolist (protocol (generix.protocol:list-protocols))
      (let ((name (generix.protocol:protocol-name protocol)))
        (push (registry-record "sym" name (string-downcase name)
                               (registry-source root (generix.protocol:protocol-source-location protocol))
                               (generix.protocol:protocol-documentation protocol)
                               (registry-owner name))
              records)))
    records))

(defun registry-key-name (command argument)
  (if argument
      (format nil "~(~A ~A~A~)" command (if (keywordp argument) ":" "") argument)
      (string-downcase command)))

(defun registry-keys (bindings descriptor source)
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
                                           (registry-owner command))
                          (list :chords ranked)))))

(defun handler-source (root handler)
  (when (functionp handler)
    (let ((location (sb-introspect:find-definition-source handler)))
      (when location
        (registry-source root (sb-introspect:definition-source-pathname location))))))

(defun registry-mcp (root)
  ;; JSON descriptors omit source metadata. Prefer the extension handler's
  ;; definition and fall back to the catalog for built-in tools.
  (let ((records nil))
    (flet ((catalog (tools server extensions source)
             (map nil (lambda (tool)
                        (let* ((name (gethash "name" tool))
                               (handler (cddr (assoc name extensions :test #'equal))))
                          (push (registry-record "mcp" name name
                                                 (or (handler-source root handler) source)
                                                 (gethash "description" tool) server)
                                records)))
                  tools)))
      (catalog (generix.gbc-studio::gbc-mcp-tool-definitions)
               generix.gbc-studio::*%mcp-server-name*
               generix.gbc-studio::*%extra-mcp-tools*
               "generix/apps/gbc-studio/mcp-server.lisp")
      (catalog (generix.workbench:list-workbench-mcp-tools)
               generix.workbench::*%wb-mcp-server-name*
               generix.workbench::*%wb-extra-mcp-tools*
               "generix/apps/workbench/workbench-mcp.lisp"))
    (dolist (tool (generix.agent-bus:list-bus-tools))
      (let ((name (generix.agent-bus:bus-tool-name tool)))
        (unless (eq tool (gethash name generix.agent-bus::*federated-tools*))
          (push (registry-record "mcp" name name
                                 (or (handler-source root (generix.agent-bus:bus-tool-handler tool))
                                     "generix/apps/agent-bus/bus.lisp")
                                 (generix.agent-bus:bus-tool-description tool) "generix")
                records))))
    records))

(defun extract-records (generix-root)
  "Return portable Handbook records for a freshly loaded Generix checkout."
  (let* ((root (namestring (truename (uiop:ensure-directory-pathname generix-root))))
         (bindings (generix.protocol:keymap-default-bindings
                    (generix.protocol:find-keymap :global-wm)))
         (records (nconc (registry-mcp root) (registry-symbols root))))
    (dolist (cmd (generix.protocol:list-commands))
      (let ((name (generix.protocol:command-name cmd))
            (source (registry-source root (generix.protocol:command-source-location cmd))))
        (push (registry-record "cmd" name (string-downcase name) source
                               (generix.protocol:command-documentation cmd) (registry-owner name))
              records)
        (setf records (nconc (registry-keys bindings cmd source) records))))
    (dolist (setting (generix.protocol:list-settings))
      (let ((name (generix.protocol:setting-name setting)))
        (push (registry-record "setting" name (string-downcase name)
                               (registry-source root (generix.protocol:setting-source-location setting))
                               (generix.protocol:setting-documentation setting))
              records)))
    (dolist (app (generix.protocol:list-applications))
      (push (registry-record "app" (generix.protocol:application-name app)
                             (generix.protocol:application-title app)
                             (registry-source root (generix.protocol:application-source-location app))
                             (generix.protocol:application-documentation app))
            records))
    (dolist (card (generix.workbench-tour:tour-cards))
      (push (registry-record "tour" (generix.workbench-tour:card-id card)
                             (generix.workbench-tour:card-title card)
                             "generix/apps/workbench/workbench-tour.lisp"
                             (generix.workbench-tour:card-prompt card))
            records))
    (dolist (mode (generix.workbench:list-workbench-modes))
      (let ((chord (generix.workbench::extension-key-chord mode)))
        (push (append (registry-record "mode" (generix.workbench::extension-id mode)
                                       (generix.workbench::extension-label mode)
                                       "generix/apps/workbench/workbench.lisp"
                                       (generix.workbench::extension-description mode))
                      (list :chords (when chord (list chord))))
              records)))
    records))
