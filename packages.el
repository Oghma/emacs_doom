;; -*- no-byte-compile: t; -*-
;;; ~/.doom.d/packages.el

(package! org-super-agenda)
(package! ultra-scroll)
(package! ghostel)
(package! noir-ts-mode)

;; forge-ai: AI agent orchestration
(package! forge-ai :recipe (:host github :repo "Oghma/emacs-forge-ai" :protocol ssh))
;; Uncomment below for the optional ACP backend (requires API keys):
;; (package! agent-shell)
;; (package! acp)