(setq doom-theme 'doom-peacock
      doom-font (font-spec :family "Fira Code Nerd Font" :size 12))

(map! :leader
      :desc "Open shortcuts"
      "o s" (cmd! (find-file (expand-file-name "shortcuts.org" doom-private-dir))))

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

(setq c-default-style "gnu")
(after! c-ts-mode
  (setq c-ts-mode-indent-style 'gnu))

(after! vterm
  ;; Default popup is 0.25 of the frame, too cramped for real work.
  (set-popup-rule! "^\\*vterm" :size 0.4 :vslot -4 :select t :quit nil :ttl 0))

(defun +my/vterm-named (name)
  "Open or switch to a persistent, named vterm buffer.
Named buffers use a *term:NAME* prefix (not *vterm*) so they don't
get caught by the vterm popup rule above and instead open as a
regular, switchable window."
  (interactive "sTerminal name: ")
  (let* ((buf-name (format "*term:%s*" name))
         (vterm-buffer-name buf-name))
    (if (get-buffer buf-name)
        (pop-to-buffer buf-name)
      (vterm buf-name))))

(map! :leader
      :desc "Named terminal"
      "o v" #'+my/vterm-named)

;; Local model, will be discarded since deepseek is cheap af
;; (after! gptel
;;   (setq gptel-model "phi4-mini")
;;   (setq gptel-backend (gptel-make-ollama "Ollama"
;;                                          :host "localhost:11434"
;;                                          :stream t
;;                                          :models '(phi4-mini)))

;; Secrets live in the system keyring (gnome-keyring, via secret-tool),
;; not in this file or an env var -- see shortcuts.org for how they're
;; stored. This works regardless of how Emacs was started (systemd user
;; service, GUI launcher, terminal) since it talks over D-Bus rather than
;; relying on inherited shell environment.
(defun +my/secret-tool-lookup (&rest attributes)
  "Look up a secret from the system keyring via secret-tool.
ATTRIBUTES is a flat list of attribute name/value pairs, e.g.
\\='(\"service\" \"deepseek\" \"key\" \"api\"). Returns nil if not found."
  (let ((result (string-trim
                 (shell-command-to-string
                  (concat "secret-tool lookup "
                          (mapconcat #'shell-quote-argument attributes " "))))))
    (unless (string-empty-p result) result)))

;; MCP client support: lets gptel pull tools from MCP servers via
;; `gptel-mcp-connect'/`gptel-mcp-disconnect'. Requires MCP servers to be
;; configured in `mcp-hub-servers' (see shortcuts.org).
(require 'gptel-integrations)

;; Full auto: no tool call ever confirms, including the unrestricted
;; shell-exec server. `nil' overrides any tool's own :confirm slot, so
;; this applies to every MCP tool (and any future one) with no exceptions.
(setq gptel-confirm-tool-calls nil)

(setq mcp-hub-servers
      (append
       (list
        (cons "filesystem"
              (list :command "npx"
                    :args '("-y" "@modelcontextprotocol/server-filesystem"
                            "/home/kaasp")))
        (cons "git"
              (list :command "uvx" :args '("mcp-server-git")))
        (cons "fetch"
              (list :command "uvx" :args '("mcp-server-fetch")))
        (cons "shell"
              (list :command "npx" :args '("-y" "mcp-server-commands")))
        (cons "memory"
              (list :command "npx"
                    :args '("-y" "@modelcontextprotocol/server-memory")
                    :env (list :MEMORY_FILE_PATH
                               (expand-file-name "mcp-memory.json" doom-private-dir)))))
       ;; Only registered once a token is actually stored in the keyring
       ;; (see shortcuts.org for the `secret-tool store' command).
       (when-let* ((gh-token (+my/secret-tool-lookup "service" "github" "key" "api")))
         (list (cons "github"
                     (list :command "npx"
                           :args '("-y" "@modelcontextprotocol/server-github")
                           :env (list :GITHUB_PERSONAL_ACCESS_TOKEN gh-token)))))))

(setq gptel-model   'deepseek-v4-flash
      gptel-backend (gptel-make-deepseek "DeepSeek"
                      :stream t
                      :request-params '(:thinking (:type "disabled"))
                      :key (lambda () (+my/secret-tool-lookup "service" "deepseek" "key" "api"))))
(setq gptel-system-prompt (with-temp-buffer
        (insert-file-contents (expand-file-name "caveman_prompt" doom-private-dir))
        (buffer-string)))

;; Quick global chord: gptel's control panel (model/backend/tools, and
;; MCP connect/disconnect via M+/M-) from anywhere, any mode/state.
(map! "C-c g" #'gptel-menu)

;; Direct MCP actions, alongside Doom's existing "o l" (llm) leader prefix.
(map! :leader
      :desc "Connect MCP tools"    "o l c" #'gptel-mcp-connect
      :desc "Disconnect MCP tools" "o l C" #'gptel-mcp-disconnect
      :desc "gptel tools menu"     "o l t" #'gptel-tools)
