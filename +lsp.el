;;; +lsp.el -*- lexical-binding: t; -*-

;; LSP Performance tuning
(after! lsp-mode
  (setq lsp-idle-delay 0.5
        lsp-log-io nil
        lsp-enable-file-watchers nil
        lsp-headerline-breadcrumb-enable t
        lsp-signature-auto-activate nil))  ; or '(:on-trigger-char t) if you prefer

;; Python LSP settings
(after! lsp-pyright
  (setq lsp-pyright-multi-root nil))

;; Rust LSP settings
(after! lsp-rust
  (setq lsp-rust-analyzer-server-display-inlay-hints t
        lsp-rust-analyzer-display-chaining-hints t
        lsp-rust-analyzer-display-parameter-hints t
        lsp-rust-analyzer-cargo-watch-command "clippy"))
