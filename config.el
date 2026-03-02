;;; config.el --- description -*- lexical-binding: t; -*-

(load! "+mac")
(load! "+ui")
(load! "+completion")
(load! "+git")
(load! "+lsp")
(load! "+org-core")
(load! "+org-projects")
(load! "+org-capture")
(load! "+org-agenda")
(load! "+bindings")

(defvar my/prettier-solidity-plugin-candidates
  '("/opt/homebrew/lib/node_modules/prettier-plugin-solidity/src/index.js"
    "/usr/local/lib/node_modules/prettier-plugin-solidity/src/index.js")
  "Known global install locations for prettier-plugin-solidity.")

(defvar my/prettier-solidity-plugin-path
  (catch 'plugin
    (dolist (candidate my/prettier-solidity-plugin-candidates)
      (when (file-exists-p candidate)
        (throw 'plugin candidate))))
  "Resolved path to prettier-plugin-solidity, if available.")

(after! (solidity-mode format)
  (if (not (executable-find "npx"))
      (message "[doom] npx not found; prettier-solidity formatter not configured.")
    (unless my/prettier-solidity-plugin-path
      (message "[doom] prettier-plugin-solidity not found in known global paths; using plain prettier."))
    (set-formatter! 'prettier-solidity
      (if my/prettier-solidity-plugin-path
          `("npx" "prettier" "--stdin-filepath" "--plugin"
            ,my/prettier-solidity-plugin-path filepath)
        '("npx" "prettier" "--stdin-filepath" filepath))
      :modes '(solidity-mode))))

(setq-hook! 'python-mode-hook +format-with 'ruff)
