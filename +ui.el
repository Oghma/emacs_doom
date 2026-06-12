;;; +ui.el -*- lexical-binding: t; -*-

(setq confirm-kill-emacs #'yes-or-no-p)

(setq display-line-numbers-type t)

(setq-default fill-column 100)
(add-hook 'prog-mode-hook #'display-fill-column-indicator-mode)

(winner-mode 1)

;; N Λ N O look (https://github.com/ronisbr/doom-nano-themes)
;; Switch to 'doom-nano-light for the light variant.
(setq doom-theme 'doom-nano-dark)

;; Roboto Mono/Slab are the canonical N Λ N O fonts (brew install --cask
;; font-roboto-mono font-roboto-slab). Fall back to JetBrains Mono: a missing
;; `doom-font' signals `doom-font-error' during `after-init-hook', which aborts
;; theme loading and every `doom-first-*-hook' (no vertico, no corfu, ...).
;; NOTE `find-font' misses these variable-weight fonts on the emacs-mac port;
;; `font-family-list' sees them.
(let ((mono (if (member "Roboto Mono" (font-family-list))
                "Roboto Mono" "JetBrains Mono"))
      (serif (if (member "Roboto Slab" (font-family-list))
                 "Roboto Slab" "JetBrains Mono")))
  (setq doom-font (font-spec :family mono :size 14)
        doom-variable-pitch-font (font-spec :family serif :size 14)
        doom-big-font (font-spec :family mono :size 20)))

;; Nano-style frame padding
(add-to-list 'default-frame-alist '(internal-border-width . 24))

(use-package! doom-nano-modeline
  :config
  ;; The modeline assumes evil and reads `evil-state' unguarded; evil is
  ;; disabled in init.el, so render with the evil-state segment hidden.
  (defadvice! +doom-nano-modeline-hide-evil-a (args)
    "Force the HIDE-EVIL-MODE argument of `doom-nano-modeline--render' to t."
    :filter-args #'doom-nano-modeline--render
    (list (nth 0 args) (nth 1 args) t))
  (doom-nano-modeline-mode 1)
  (global-hide-mode-line-mode 1))

(after! lsp-ui
  (setq lsp-ui-sideline-show-diagnostics t))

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
