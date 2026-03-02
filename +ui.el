;;; +ui.el -*- lexical-binding: t; -*-

(defvar my/confirm-kill-emacs-behavior #'yes-or-no-p
  "Behavior for `confirm-kill-emacs'.
Set to nil to disable confirmations.")

(setq confirm-kill-emacs my/confirm-kill-emacs-behavior)

(when (featurep :system 'macos)
  (add-to-list 'default-frame-alist '(ns-transparent-titlebar . t))
  (add-to-list 'default-frame-alist '(ns-appearance . dark)))

(setq display-line-numbers-type t)

(setq-default fill-column 100)
(add-hook 'prog-mode-hook #'display-fill-column-indicator-mode)

(winner-mode 1)

(after! lsp-ui
  (setq lsp-ui-sideline-show-diagnostics t))

(if (display-graphic-p)
    (setq doom-theme 'doom-one)
  (setq doom-theme 'doom-gruvbox))
