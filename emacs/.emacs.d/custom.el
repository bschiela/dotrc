;;; -*- lexical-binding: t -*-
(custom-set-variables
 ;; custom-set-variables was added by Custom.
 ;; If you edit it by hand, you could mess it up, so be careful.
 ;; Your init file should contain only one such instance.
 ;; If there is more than one, they won't work right.
 '(calendar-latitude 40.7128)
 '(calendar-location-name "New York City")
 '(calendar-longitude -74.006)
 '(citar-org-node-fallback-org-capture-template-key "n")
 '(citar-org-node-new-node-title-template "${=key=}")
 '(evil-undo-system 'undo-redo)
 '(fill-column 88)
 '(org-agenda-files '("~/workspace/orgmode/main.org" "~/workspace/orgmode/log.org"))
 '(org-checkbox-hierarchical-statistics nil)
 '(org-file-apps
   '(("\\.\\(png\\|jpe?g\\|gif\\|svg\\|webp\\|tiff?\\)\\'" . system)
     ("\\.pptx\\'" . "open %s") (auto-mode . emacs) (directory . emacs)
     ("\\.mm\\'" . default) ("\\.x?html?\\'" . default) ("\\.pdf\\'" . default)))
 '(org-id-link-to-org-use-id 'create-if-interactive)
 '(org-list-allow-alphabetical t)
 '(org-mem-updater-mode t)
 '(org-mem-watch-dirs '("~/workspace/orgmode"))
 '(org-node-creation-fn 'org-node-new-file)
 '(org-node-file-directory-ask "~/workspace/orgmode/nodes")
 '(org-todo-keywords
   '((sequence
      "TODO(t)" "NEXT(n)" "WIP(w!)" "BLOCKED(b@)" "|" "DONE(d!)" "CANCELLED(c@)")))
 '(package-selected-packages
   '(aggressive-indent
     citar-org-node
     elisp-autofmt
     evil-org
     marginalia
     orderless
     powerline
     transient
     vertico)))
(custom-set-faces
 ;; custom-set-faces was added by Custom.
 ;; If you edit it by hand, you could mess it up, so be careful.
 ;; Your init file should contain only one such instance.
 ;; If there is more than one, they won't work right.
 '(org-agenda-done ((t (:foreground "gray")))))
