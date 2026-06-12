;;; ~/.doom.d/+completion.el -*- lexical-binding: t; -*-

(after! corfu
  (setq corfu-auto t
        corfu-auto-delay 0.15
        corfu-auto-prefix 2))

;; Consult-dir for better directory navigation
(use-package! consult-dir
  :bind (("C-x C-d" . consult-dir)
         :map vertico-map
         ("C-x C-d" . consult-dir)
         ("C-x C-j" . consult-dir-jump-file)))
