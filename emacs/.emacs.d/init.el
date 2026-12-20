;;; init.el -*- lexical-binding: t -*-

(setq inhibit-startup-screen t)

(setq custom-file "~/.emacs.d/custom.el")
(when (file-exists-p custom-file)
  (load custom-file))

(setq-default default-input-method "TeX")
(add-hook 'text-mode-hook 'turn-on-auto-fill)

;;; open links in browser from WSL
(let ((cmd-exe "/mnt/c/Windows/System32/cmd.exe")
      (cmd-args '("/c" "start")))
  (when (file-exists-p cmd-exe)
    (setq
     browse-url-generic-program cmd-exe
     browse-url-generic-args cmd-args
     browse-url-browser-function 'browse-url-generic)))

(require 'package)
(add-to-list 'package-archives '("melpa" . "https://melpa.org/packages/"))
(add-to-list 'package-archives '("melpa-stable" . "https://stable.melpa.org/packages/"))
(setq package-enable-at-startup nil)
(setq package-install-upgrade-built-in t)
(package-initialize)

;;; use-package
(unless (package-installed-p 'use-package)
  (package-refresh-contents)
  (package-install 'use-package))
(eval-when-compile
  (require 'use-package))

;;; packages

;;; GUI Emacs launched from macOS Spotlight doesn't inherit your shell PATH (needed for LaTeX)
(use-package
 exec-path-from-shell
 :ensure t
 :if (memq window-system '(mac ns))
 :config (exec-path-from-shell-initialize))

;;; minibuffer completion
(use-package vertico :ensure t :init (vertico-mode))

(use-package
 orderless
 :ensure t
 :custom
 (completion-styles '(orderless basic))
 (completion-category-overrides '((file (styles partial-completion)))))

(use-package marginalia :ensure t :init (marginalia-mode))

(use-package savehist :init (savehist-mode))

(use-package
 elisp-autofmt
 :ensure t
 :commands (elisp-autofmt-mode elisp-autofmt-buffer elisp-autofmt-region)
 ;; skip custom.el: Emacs rewrites it itself, and reformatting it clutters diffs
 :hook
 (emacs-lisp-mode
  .
  (lambda ()
    (unless (and buffer-file-name (file-equal-p buffer-file-name custom-file))
      (elisp-autofmt-mode))))
 :custom (elisp-autofmt-on-save-p 'always))
(setq evil-want-C-i-jump nil)
(setq evil-search-module 'evil-search) ;; vim-like /search behavior instead of emacs isearch

(use-package
 evil
 :ensure t
 :config
 (evil-mode t)
 (define-key evil-motion-state-map (kbd "C-z") 'suspend-frame)
 (define-key evil-motion-state-map (kbd "C-x C-z") 'evil-emacs-state)
 (define-key evil-emacs-state-map (kbd "C-z") 'suspend-frame)
 (define-key evil-emacs-state-map (kbd "C-x C-z") 'evil-exit-emacs-state)
 (define-key evil-insert-state-map (kbd "C-z") (kbd "C-q C-z"))
 (define-key evil-insert-state-map (kbd "C-x C-z") 'evil-emacs-state)
 (define-key evil-replace-state-map (kbd "C-z") (kbd "C-q C-z")))

(use-package
 org
 :ensure t
 :demand t
 :bind (("C-c a" . org-agenda) ("C-c c" . org-capture) ("C-c l" . org-store-link))
 :config
 (setq org-directory "~/workspace/orgmode")
 (setq org-tags-column -80)
 (add-to-list 'org-export-backends 'org)
 (setq org-image-actual-width nil)
 ;;; images
 (setq org-startup-with-inline-images t)
 ;; C-c C-o on an image always opens it in the macOS default app
 (add-to-list 'org-file-apps `(,(image-file-name-regexp) . system))
 ;;; logging
 (setq org-log-into-drawer t)
 (setq org-log-done t)
 (setq org-log-note-clock-out t)
 ;;; clocking
 (org-clock-persistence-insinuate)
 (setq org-clock-persist t)
 (setq org-clock-history-length 10)
 (setq org-clock-into-drawer t)
 (setq org-clock-out-when-done t)
 (setq org-clock-out-remove-zero-time-clocks t)
 ;;; agenda
 (setq org-agenda-span 'day)
 (setq org-agenda-skip-scheduled-if-done t)
 (setq org-agenda-skip-deadline-if-done t)
 (setq org-agenda-log-mode-items '(clock))
 ;;; column view
 (setq org-columns-default-format "%30ITEM %Effort{:} %CLOCKSUM")
 ;;; capture
 (setq org-capture-templates
       `(("l"
          "captain's log"
          entry
          (file+datetree ,(concat org-directory "/log.org"))
          "* %^{title} %^G\n%T%?")
         ("t"
          "task to do"
          entry
          (file+olp ,(concat org-directory "/main.org") "unfiled tasks")
          "* TODO %^{task} %^G\nCREATED: %U%?"
          :prepend t)
         ("c"
          "clock into miscellaneous task"
          entry
          (file+olp ,(concat org-directory "/main.org") "miscellaneous")
          "* %?"
          :clock-in t
          :jump-to-captured t)))
 ;;; refile
 (setq org-refile-targets '((org-agenda-files :maxlevel . 5)))
 (setq org-refile-use-outline-path 'file)
 (setq org-outline-path-complete-in-steps nil)
 (setq org-refile-allow-creating-parent-nodes 'confirm)
 ;;; latex
 (setq org-startup-with-latex-preview (display-graphic-p)))

(use-package powerline :ensure t :config (powerline-center-evil-theme))

;;; GUI theme follows macOS light/dark mode
(defun my/apply-theme (appearance)
  "Load a dark or light theme to match macOS APPEARANCE (`dark' or `light')."
  (mapc #'disable-theme custom-enabled-themes)
  (load-theme
   (if (eq appearance 'dark)
       'modus-vivendi
     'modus-operandi)
   t)
  (powerline-reset)) ; redraw the mode line in the new colors
(when (boundp 'ns-system-appearance-change-functions) ; hook provided by emacs-plus
  (add-hook 'ns-system-appearance-change-functions #'my/apply-theme)
  (when (display-graphic-p) ; also set the theme once at startup
    (my/apply-theme ns-system-appearance)))

(use-package
 evil-org
 :ensure t
 :after org
 :config
 (add-hook 'org-mode-hook 'evil-org-mode)
 (add-hook 'evil-org-mode-hook (lambda () (evil-org-set-key-theme)))
 (require 'evil-org-agenda)
 (evil-org-agenda-set-keys))

(use-package
 org-node
 :ensure t
 :after org
 :demand t
 :bind
 (("C-c n i" . org-node-insert-link)
  ("C-c n o" . org-node-find)
  ("C-c n b" . org-node-context-dwim)
  ("C-c n n" . org-node-nodeify-entry)
  ("C-c n r" . org-node-refile))
 :config
 ;; Start background in-memory indexing and auto-update :BACKLINKS: drawers
 (org-node-cache-mode 1)

 ;; Automatically write newly created node files to disk
 (advice-add 'org-node-new-file :after (lambda (&rest _) (save-buffer)))

 ;; When inserting a link, keep focus in the current buffer even if a new node file is
 ;; created in the background
 (advice-add
  'org-node-insert-link
  :around (lambda (fn &rest args) (save-window-excursion (apply fn args)))))

;; allow typing spaces when inserting links to nodes
(define-key minibuffer-local-completion-map (kbd "SPC") nil)
(define-key minibuffer-local-must-match-map (kbd "SPC") nil)

(use-package
 citar
 :ensure t
 :bind
 (("C-c b i" . citar-insert-citation)
  ("C-c b o" . citar-open)
  ("C-c b l" . citar-open-links)
  ("C-c b n" . citar-open-notes)
  ("C-c b e" . citar-open-entry))
 :custom
 ;; Specify paths
 (org-cite-global-bibliography (directory-files "~/workspace/biblib/" t "\\.bib\\'"))
 (citar-bibliography org-cite-global-bibliography)
 (citar-library-paths '("~/workspace/library/"))

 ;; Wire Citar into built-in org-cite
 (org-cite-insert-processor 'citar)
 (org-cite-follow-processor 'citar)
 (org-cite-activate-processor 'citar)

 ;; open pdfs etc. in default system viewer
 (citar-file-open-functions
  '(("html" . citar-file-open-external)
    ("pdf" . citar-file-open-external)
    (t . find-file))))

(use-package
 citar-org-node
 :ensure t
 :after (citar org-node)
 :bind (("C-c b r" . citar-org-node-open-resource))
 :config (citar-org-node-mode 1)

 ;; Automatically pass `citar-org-node-fallback-org-capture-template-key`
 ;; to `org-capture` when creating a new literature note so the picker is skipped.
 (advice-add
  'citar-open-notes
  :around
  (lambda (orig-fn &rest args)
    (cl-letf* ((orig-capture (symbol-function 'org-capture))
               ((symbol-function 'org-capture)
                (lambda (&optional goto keys)
                  (funcall orig-capture
                           goto
                           (or keys
                               citar-org-node-fallback-org-capture-template-key)))))
      (apply orig-fn args)))))
