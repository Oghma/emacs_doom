;;; +noir.el -*- lexical-binding: t; -*-

;; Register and install the Noir tree-sitter grammar on demand.
(with-eval-after-load 'treesit
  (add-to-list 'treesit-language-source-alist
               '(noir "https://github.com/hhamud/tree-sitter-noir" "main" "src"))
  (unless (treesit-language-available-p 'noir)
    (treesit-install-language-grammar 'noir)))

;; For Noir buffers, use the nearest ancestor with `Nargo.toml` as the LSP
;; workspace root. Without this, `lsp-mode` hands the repository root to
;; `nargo lsp`, which panics when the manifest lives in a sub-package
;; (e.g. `circuits/Nargo.toml`).
(defun +noir--lsp-suggest-root (orig-fn &rest args)
  (or (when (derived-mode-p 'noir-ts-mode)
        (when-let* ((file (buffer-file-name))
                    (root (locate-dominating-file file "Nargo.toml")))
          (expand-file-name root)))
      (apply orig-fn args)))
(with-eval-after-load 'lsp-mode
  (advice-add 'lsp--suggest-project-root :around #'+noir--lsp-suggest-root))

(use-package! noir-ts-mode
  :mode ("\\.nr\\'" . noir-ts-mode)
  :hook ((noir-ts-mode . lsp-deferred)
         (noir-ts-mode . lsp-lens-mode))
  :config
  (with-eval-after-load 'lsp-mode
    (add-to-list 'lsp-language-id-configuration '(noir-ts-mode . "noir"))
    (lsp-register-client
     (make-lsp-client
      :new-connection (lsp-stdio-connection '("nargo" "lsp"))
      :activation-fn (lsp-activate-on "noir")
      :major-modes '(noir-ts-mode)
      :server-id 'nargo-lsp
      :initialization-options
      (lambda ()
        (list :enableCodeLens t
              :enableInlayHints t
              :enableCompletions t
              :enableSignatureHelp t
              :enableCodeActions t))
      ;; Custom notifications feeding VS Code's Test Explorer; no lsp-mode
      ;; equivalent yet, swallow them to avoid warnings. Standard LSP code
      ;; lens (enabled above) already provides inline "Run test" actions.
      :notification-handlers
      (lsp-ht ("nargo/tests/update" #'ignore)
              ("nargo/tests/finish" #'ignore))))))
