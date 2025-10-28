;;; +ui.el -*- lexical-binding: t; -*-

;; Remove the request from killing emacs
(setq confirm-kill-emacs nil)

(add-to-list 'default-frame-alist '(ns-transparent-titlebar . t))
(add-to-list 'default-frame-alist '(ns-appearance . dark))

;; Line numbers
(setq display-line-numbers-type t)  ; absolute line numbers

;; Column indicator
(setq-default fill-column 100)
(add-hook 'prog-mode-hook #'display-fill-column-indicator-mode)

;; Winner mode for window management (undo/redo window configurations)
(winner-mode 1)

(after! lsp-ui
  (setq lsp-ui-sideline-show-diagnostics t))
