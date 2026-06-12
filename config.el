;;; config.el --- description -*- lexical-binding: t; -*-

(load! "+mac")
(load! "+ui")
(load! "+completion")
(load! "+git")
(load! "+lsp")
;; Noir is lazy-loaded: +noir.el is read only after the noir-ts-mode
;; package itself loads (triggered by the auto-mode-alist entry below on
;; the first .nr file).
(add-to-list 'auto-mode-alist '("\\.nr\\'" . noir-ts-mode))
(with-eval-after-load 'noir-ts-mode (load! "+noir"))

;; Solidity is lazy-loaded: +solidity.el is read only when a .sol file
;; activates `solidity-ts-mode'.
(autoload 'solidity-ts-mode
  (expand-file-name "+solidity" doom-user-dir)
  "Major mode for editing Solidity, powered by tree-sitter." t)
(add-to-list 'auto-mode-alist '("\\.sol\\'" . solidity-ts-mode))
(load! "+org-core")
(load! "+org-projects")
(load! "+org-capture")
(load! "+org-agenda")
(load! "+bindings")

;; Ghostel terminal
(use-package! ghostel
  :commands (ghostel ghostel-other ghostel-project)
  :config
  (setq ghostel-kill-buffer-on-exit t)
  (add-to-list 'project-switch-commands '(ghostel-project "Ghostel") t))
(load! "+forge-ai")

(setq-hook! 'python-mode-hook +format-with 'ruff)
