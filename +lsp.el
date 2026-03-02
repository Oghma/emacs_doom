;;; +lsp.el -*- lexical-binding: t; -*-

;; LSP Performance tuning
(after! lsp-mode
  (setq lsp-idle-delay 0.5
        lsp-log-io nil
        lsp-enable-file-watchers t
        lsp-headerline-breadcrumb-enable t
        lsp-signature-auto-activate nil))

(defun my/lsp-disable-file-watchers-locally ()
  "Disable LSP file watchers for the current buffer.
Useful in `.dir-locals.el' for very large repositories."
  (setq-local lsp-enable-file-watchers nil))

;; Python LSP settings
(after! lsp-pyright
  (setq lsp-pyright-multi-root nil))

;; Rust LSP settings
(after! lsp-rust
  (setq lsp-rust-analyzer-server-display-inlay-hints t
        lsp-rust-analyzer-display-chaining-hints t
        lsp-rust-analyzer-display-parameter-hints t
        lsp-rust-analyzer-cargo-watch-command "clippy"))
