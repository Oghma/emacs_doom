;;; +ui.el -*- lexical-binding: t; -*-

(setq doom-font (font-spec :family "JetBrains Mono" :size 14)
      doom-variable-pitch-font (font-spec :family "JetBrains Mono" :size 14)
      doom-big-font (font-spec :family "JetBrains Mono" :size 20))

(setq confirm-kill-emacs #'yes-or-no-p)

(when (featurep :system 'macos)
  (add-to-list 'default-frame-alist '(ns-transparent-titlebar . t))
  (add-to-list 'default-frame-alist '(ns-appearance . dark)))

(setq display-line-numbers-type t)

(setq-default fill-column 100)
(add-hook 'prog-mode-hook #'display-fill-column-indicator-mode)

(winner-mode 1)

;; N Λ N O look (https://github.com/ronisbr/doom-nano-themes)
;; Switch to 'doom-nano-light for the light variant.
(setq doom-theme 'doom-nano-dark)

(setq doom-font (font-spec :family "Roboto Mono" :size 14)
      doom-variable-pitch-font (font-spec :family "Roboto Slab" :size 14))

;; Nano-style frame padding
(add-to-list 'default-frame-alist '(internal-border-width . 24))

(use-package! doom-nano-modeline
  :config
  (doom-nano-modeline-mode 1)
  (global-hide-mode-line-mode 1))

(after! lsp-ui
  (setq lsp-ui-sideline-show-diagnostics t))

(if (display-graphic-p)
    (setq doom-theme 'doom-one)
  (setq doom-theme 'doom-gruvbox))

(use-package! ultra-scroll
  :init
  (setq scroll-conservatively 3
        scroll-margin 0)
  :config
  (ultra-scroll-mode 1))

;; Centralize backup and autosave files
(setq make-backup-files t
      backup-directory-alist `(("." . ,(expand-file-name "backups" doom-cache-dir)))
      auto-save-file-name-transforms `((".*" ,(expand-file-name "autosave/" doom-cache-dir) t))
      delete-old-versions t
      kept-new-versions 6
      kept-old-versions 2
      version-control t)

;; Recentf exclusions
(after! recentf
  (add-to-list 'recentf-exclude (expand-file-name "straight" doom-local-dir))
  (add-to-list 'recentf-exclude "^/ssh:")
  (add-to-list 'recentf-exclude "\\.org_archive$")
  (setq recentf-max-saved-items 200))

;; Spell-check language
(after! ispell
  (setq ispell-dictionary "en_US"))

(after! smartparens
  (defun sp-lisp-in-lisp-src-block-p (_id _action _context)
    "Return non-nil when point is in a Lisp Org src block.
This override prevents Smartparens from invoking Org parser APIs in
non-Org buffers."
    (and (derived-mode-p 'org-mode)
         (org-in-src-block-p)
         (let* ((element (org-element-at-point))
                (lang (org-element-property :language element))
                (mode (intern (concat
                               (if (string= lang "elisp") "emacs-lisp" lang)
                               "-mode"))))
           (memq mode sp-lisp-modes)))))
