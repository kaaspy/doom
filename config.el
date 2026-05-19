(setq doom-theme 'doom-peacock
      doom-font (font-spec :family "JetBrains Mono" :size 15))



;; Auto reload files changed on disk
(global-auto-revert-mode t)

;; No kill confirm
(setq confirm-kill-emacs nil)

(custom-theme-set-faces! 'doom-peacock
  '(org-level-8 :inherit outline-8 :height 1.0)
  '(org-level-7 :inherit outline-7 :height 1.0)
  '(org-level-6 :inherit outline-6 :height 1.0)
  '(org-level-5 :inherit outline-5 :height 1.0)
  '(org-level-4 :inherit outline-4 :height 1.1)
  '(org-level-3 :inherit outline-3 :height 1.2)
  '(org-level-2 :inherit outline-2 :height 1.3)
  '(org-level-1 :inherit outline-1 :height 1.4)
  '(org-document-title :height 1.3 :bold t :underline nil))

;; Auto reload buffer
(setq dired-auto-revert-buffer t)

;; Wdired
(map! :map dired-mode-map
      :leader
      :desc "Wdired mode"
      "e" #'wdired-change-to-wdired-mode)

(setq corfu-auto-delay 0.1
      corfu-popupinfo-delay '(0.5 . 0.3))

;; Make the linter detect forge libs
(setq solidity-flycheck-use-project t)
