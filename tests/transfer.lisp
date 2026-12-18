;;;; Load after :generix. No clipboard, host, registry, or session required.
(in-package #:generix-handbook)

(defun run-transfer-tests ()
  (let* ((generix.session::*session-step-pollers* nil)
         (generix.session::*active-session* nil)
         (generix.epoch::*apps* nil)
         (generix.epoch::*active-approval* nil)
         (generix.world::*pending-job* nil)
         (generix.sound::*sound-player-command* nil)
         (a (make-string 64 :initial-element #\a))
         (b (make-string 64 :initial-element #\b))
         (base (list :id "gen-011" :scope :user :running-p t :active-p t :known-good-p t
                     :publish-archive-p t :replica-archive-p t
                     :metadata (list :origin :user-verified :registry "sample"
                                     :channel "desktop/x86_64" :bundle-sha256 a)))
         (child (list :id "local-012" :scope :user :publish-archive-p t :replica-archive-p nil
                      :metadata (list :origin :local :parent "gen-011" :bundle-sha256 b)))
         (inventory
           (list :provider :world :desktops (list base child)
                 :status '(:running "gen-011" :active "gen-011" :known-good "gen-011"
                           :os-snapshot "os-004")
                 :snapshots '((:id "os-004" :subvol "@snapshots/os-004" :active-p t
                               :known-good-p t :boot-mode :writable :restore-mode :read-only
                               :created-at 4006475400 :metadata (:restore-id "0154209d41b3431c"
                                 :restore-subvol "@restore-points/os-004")))
                 :approval '(:available t :operations (:replica-export :replica-import :replica-prepare))
                 :replication
                 (list :available t :peers '("alder" "birch") :home t :directory "/example/exchange"
                       :inbox '("rep-example.epoch")
                       :stored (list (list :id "rep-example" :desktop "gen-011" :peer "alder"
                                           :digest a :kernel "6.18" :arch :x86_64
                                           :source "@restore-points/os-004" :captured 4006476200
                                           :base-created 4006475400 :home nil)))))
         (app (make-instance 'generix.epoch:epoch-app :auto-load nil :snapshot inventory)))
    (unwind-protect
         (labels ((node (key) (generix.ui:ui-find-node (generix.ui:ui-app-root app) key))
                  (click (key)
                    (assert (member key '(:cancel :recipient :capture :home-choice :herb-registry)))
                    (funcall (generix.ui::button-on-click (node key)))
                    (assert (not (generix.epoch::problem-p app)))))
           (setf (generix.epoch::registries app)
                 '((:name "sample" :kind :herbarium :epoch-config "/example/registries.sexp")
                   (:name "other" :kind :herbarium :epoch-config "/example/registries.sexp")))
           (generix.epoch::start-transfer app "gen-011")
           (assert (and (node :copy-reference) (not (node :publish))))
           (assert (equal (generix.epoch::pull-command "sample" "desktop/x86_64" "gen-011" a)
                          (concatenate 'string "lilac-ctl world pull --registry sample "
                                       "--channel desktop/x86_64 --id gen-011 --sha256 " a)))
           (assert (handler-case
                       (progn (generix.epoch::pull-command "sample" "desktop/x86_64" "gen-011" "aa") nil)
                     (error () t)))
           (generix.epoch::start-transfer app "local-012")
           (assert (generix.ui:ui-enabled-p (node :publish)))
           (generix.epoch::send-plan app)
           (assert (member b (generix.epoch::plan-details (generix.epoch::pending-plan app))
                           :test #'equal))
           (click :cancel)
           (assert (null (generix.epoch::pending-plan app)))
           (generix.epoch::send-plan app)
           (click :herb-registry)
           (assert (and (null (generix.epoch::pending-plan app))
                        (equal "other" (generix.epoch::registry-name app))))
           (generix.epoch::send-plan app)
           (setf (generix.ui:ui-value (node :channel)) "other/channel")
           ;; Prevent job submission even on a regression in the destination check.
           (let ((generix.world::*pending-job* '("Fixture")))
             (assert (handler-case
                         (progn (generix.epoch::accept-plan app (generix.epoch::pending-plan app)) nil)
                       (error (e) (search "Publication destination changed" (princ-to-string e))))))

           ;; Same archive selection, different stores.
           (setf (generix.epoch::transfer-kind app) :replica)
           (generix.epoch::select-object app :transfer-kind :replica)
           (assert (not (generix.ui:ui-enabled-p (node :export))))
           (setf (generix.epoch::transfer-source app) "gen-011")
           (generix.epoch::rebuild app)
           (assert (generix.ui:ui-enabled-p (node :export)))
           (assert (not (generix.epoch::include-home-p app)))
           (click :home-choice)
           (assert (generix.epoch::include-home-p app))
           (click :recipient)
           (assert (equal "birch" (generix.epoch::replica-peer app)))
           (assert (not (generix.epoch::include-home-p app)))
           (click :capture)
           (assert (equal "os-004" (generix.epoch::capture app)))
           (generix.epoch::select-object app :incoming "rep-example.epoch")
           (assert (and (node :import) (not (node :export))))
           (generix.epoch::select-object app :stored "rep-example")
           (assert (and (node :prepare) (not (node :import))))

           ;; Only inert closures here, even if the stale-review guard regresses.
           (let* ((fired nil) (action (lambda () (setf fired t))))
             (generix.epoch::preview app "Draft" '("Synthetic") "Continue" action)
             (let ((old (generix.epoch::pending-plan app)))
               (generix.epoch::preview app "Draft" '("Synthetic") "Continue" action)
               (assert (handler-case (progn (generix.epoch::accept-plan app old) nil)
                         (error (e) (search "plan changed" (princ-to-string e)))))
               (assert (and (not fired) (generix.epoch::pending-plan app)))))
           (assert (not (or generix.world::*pending-job* (generix.epoch::loading app))))
           t)
      (generix.windows:app-window-closing app nil))))
