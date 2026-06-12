;;; +solidity.el -*- lexical-binding: t; -*-

;; Custom Solidity major-mode based on tree-sitter (`treesit') and the
;; @nomicfoundation/solidity-language-server LSP. Replaces the legacy
;; `solidity-mode' + `solidity-flycheck' stack from the Doom :lang solidity
;; module, which doesn't understand Foundry remappings.

(require 'treesit)

;;
;;; Tree-sitter grammar

(add-to-list 'treesit-language-source-alist
             '(solidity "https://github.com/JoranHonig/tree-sitter-solidity"))
(unless (treesit-language-available-p 'solidity)
  (treesit-install-language-grammar 'solidity))

;;
;;; Syntax table

(defvar solidity-ts-mode-syntax-table
  (let ((table (make-syntax-table)))
    (modify-syntax-entry ?/  ". 124b" table)
    (modify-syntax-entry ?*  ". 23"   table)
    (modify-syntax-entry ?\n "> b"    table)
    (modify-syntax-entry ?\" "\""     table)
    (modify-syntax-entry ?_  "_"      table)
    table)
  "Syntax table for `solidity-ts-mode'.")

;;
;;; Font-lock

(defvar solidity-ts-mode--keywords
  '("pragma" "contract" "abstract" "interface" "library" "is"
    "struct" "enum" "event" "using" "assembly" "emit"
    "public" "internal" "private" "external"
    "pure" "view" "payable"
    "modifier" "memory" "storage" "calldata"
    "constant" "indexed" "anonymous"
    "new" "delete"
    "override")
  "Standalone Solidity keywords for tree-sitter font-lock.
`unchecked' and `virtual' are named nodes in the grammar (see
`$.unchecked' / `$.virtual' in JoranHonig/tree-sitter-solidity)
and are matched separately in the keyword feature below.")

(defvar solidity-ts-mode--operators
  '("&&" "||" ">>" "<<" "&" "^" "|"
    "+" "-" "*" "/" "%" "**"
    "<" ">" "<=" ">="
    "==" "!=" "!"
    "=" "+=" "-=" "*=" "/=" "%="
    "?" ":" "=>")
  "Solidity operators for tree-sitter font-lock.")

(defvar solidity-ts-mode--font-lock-settings
  (treesit-font-lock-rules
   :language 'solidity
   :feature 'comment
   '((comment) @font-lock-comment-face)

   :language 'solidity
   :feature 'string
   '([(string) (hex_string_literal) (unicode_string_literal)
      (yul_string_literal)] @font-lock-string-face)

   :language 'solidity
   :feature 'number
   '([(number_literal) (yul_decimal_number) (yul_hex_number)]
     @font-lock-number-face)

   :language 'solidity
   :feature 'constant
   '([(true) (false)] @font-lock-constant-face
     (enum_value) @font-lock-constant-face)

   :language 'solidity
   :feature 'keyword
   `([,@solidity-ts-mode--keywords] @font-lock-keyword-face
     ["for" "while" "do" "if" "else" "break" "continue"
      "try" "catch"
      "return" "returns" "function" "import"]
     @font-lock-keyword-face
     [(unchecked) (virtual)] @font-lock-keyword-face)

   :language 'solidity
   :feature 'type
   '((type_name) @font-lock-type-face
     (primitive_type) @font-lock-type-face
     (user_defined_type (identifier) @font-lock-type-face)
     (payable_conversion_expression "payable" @font-lock-type-face))

   :language 'solidity
   :feature 'definition
   '((struct_declaration name: (identifier) @font-lock-type-face)
     (enum_declaration name: (identifier) @font-lock-type-face)
     (contract_declaration name: (identifier) @font-lock-type-face)
     (library_declaration name: (identifier) @font-lock-type-face)
     (interface_declaration name: (identifier) @font-lock-type-face)
     (event_definition name: (identifier) @font-lock-type-face)
     (function_definition name: (identifier) @font-lock-function-name-face)
     (modifier_definition name: (identifier) @font-lock-function-name-face)
     (constructor_definition "constructor" @font-lock-function-name-face)
     (fallback_receive_definition "receive" @font-lock-function-name-face)
     (fallback_receive_definition "fallback" @font-lock-function-name-face))

   ;; Tree-sitter anchor `.' clashes with the Emacs Lisp reader's
   ;; dotted-pair syntax, so the call_expression queries below must be
   ;; passed as a string.
   :language 'solidity
   :feature 'function
   "(modifier_invocation (identifier) @font-lock-function-call-face)
    (call_expression
     . (_ (member_expression property: (_) @font-lock-function-call-face)))
    (call_expression
     . (expression (identifier)) @font-lock-function-call-face)
    (yul_function_call function: (yul_identifier) @font-lock-function-call-face)
    (yul_evm_builtin) @font-lock-builtin-face"

   :language 'solidity
   :feature 'property
   '((member_expression property: (identifier) @font-lock-property-use-face)
     (struct_member name: (identifier) @font-lock-property-name-face)
     (struct_field_assignment name: (identifier) @font-lock-property-name-face))

   :language 'solidity
   :feature 'variable
   '((parameter name: (identifier) @font-lock-variable-name-face)
     (event_parameter name: (identifier) @font-lock-variable-name-face))

   :language 'solidity
   :feature 'operator
   `([,@solidity-ts-mode--operators] @font-lock-operator-face)

   :language 'solidity
   :feature 'bracket
   '(["(" ")" "[" "]" "{" "}"] @font-lock-bracket-face)

   :language 'solidity
   :feature 'delimiter
   '(["." "," ";"] @font-lock-delimiter-face))
  "Tree-sitter font-lock settings for `solidity-ts-mode'.")

;;
;;; Indentation

(defvar solidity-ts-mode--indent-offset 4
  "Default indentation offset for `solidity-ts-mode'.")

(defvar solidity-ts-mode--indent-rules
  `((solidity
     ((parent-is "source_file") column-0 0)
     ((node-is "}") parent-bol 0)
     ((node-is ")") parent-bol 0)
     ((node-is "]") parent-bol 0)
     ((parent-is "contract_body")        parent-bol ,solidity-ts-mode--indent-offset)
     ((parent-is "struct_body")          parent-bol ,solidity-ts-mode--indent-offset)
     ((parent-is "enum_body")            parent-bol ,solidity-ts-mode--indent-offset)
     ((parent-is "block_statement")      parent-bol ,solidity-ts-mode--indent-offset)
     ((parent-is "function_body")        parent-bol ,solidity-ts-mode--indent-offset)
     ((parent-is "if_statement")         parent-bol ,solidity-ts-mode--indent-offset)
     ((parent-is "for_statement")        parent-bol ,solidity-ts-mode--indent-offset)
     ((parent-is "while_statement")      parent-bol ,solidity-ts-mode--indent-offset)
     ((parent-is "do_while_statement")   parent-bol ,solidity-ts-mode--indent-offset)
     ((parent-is "try_statement")        parent-bol ,solidity-ts-mode--indent-offset)
     ((parent-is "parameter_list")       parent-bol ,solidity-ts-mode--indent-offset)
     ((parent-is "argument_list")        parent-bol ,solidity-ts-mode--indent-offset)
     ((parent-is "tuple_expression")     parent-bol ,solidity-ts-mode--indent-offset)
     ((parent-is "array_access")         parent-bol ,solidity-ts-mode--indent-offset)
     ((parent-is "yul_block")            parent-bol ,solidity-ts-mode--indent-offset)
     (no-node parent-bol 0)))
  "Tree-sitter indent rules for `solidity-ts-mode'.")

;;
;;; Imenu / defun navigation

(defvar solidity-ts-mode--imenu-settings
  '(("Contract"  "\\`contract_declaration\\'"    nil nil)
    ("Interface" "\\`interface_declaration\\'"   nil nil)
    ("Library"   "\\`library_declaration\\'"     nil nil)
    ("Struct"    "\\`struct_declaration\\'"      nil nil)
    ("Enum"      "\\`enum_declaration\\'"        nil nil)
    ("Function"  "\\`function_definition\\'"     nil nil)
    ("Modifier"  "\\`modifier_definition\\'"     nil nil)
    ("Event"     "\\`event_definition\\'"        nil nil))
  "Tree-sitter imenu settings for `solidity-ts-mode'.")

(defun solidity-ts-mode--defun-name (node)
  "Return the text of NODE's `name' field, or nil."
  (when-let* ((name (treesit-node-child-by-field-name node "name")))
    (treesit-node-text name t)))

;;
;;; Major mode

;;;###autoload
(define-derived-mode solidity-ts-mode prog-mode "Solidity[ts]"
  "Major mode for editing Solidity, powered by tree-sitter."
  :syntax-table solidity-ts-mode-syntax-table
  (setq-local comment-start "// "
              comment-end ""
              comment-start-skip "\\(?://+\\|/\\*+\\)\\s *"
              indent-tabs-mode nil)
  (when (treesit-ready-p 'solidity)
    (treesit-parser-create 'solidity)
    (setq-local treesit-font-lock-settings solidity-ts-mode--font-lock-settings)
    (setq-local treesit-font-lock-feature-list
                '((comment string number)
                  (keyword type definition constant)
                  (function property variable)
                  (operator bracket delimiter)))
    (setq-local treesit-simple-indent-rules solidity-ts-mode--indent-rules)
    (setq-local treesit-simple-imenu-settings solidity-ts-mode--imenu-settings)
    (setq-local treesit-defun-name-function #'solidity-ts-mode--defun-name)
    (setq-local treesit-defun-type-regexp
                (rx bos
                    (or "function_definition" "modifier_definition"
                        "constructor_definition" "fallback_receive_definition"
                        "event_definition"
                        "contract_declaration" "interface_declaration"
                        "library_declaration"
                        "struct_declaration" "enum_declaration")
                    eos))
    (treesit-major-mode-setup)))

;;
;;; LSP integration (Nomic Foundation solidity-language-server)

;; The lsp-mode upstream client (`lsp-solidity.el') already registers a client
;; activated on language IDs "solidity" and "sol". We just map our major-mode
;; to the "solidity" language ID so the client picks it up.
(with-eval-after-load 'lsp-mode
  (add-to-list 'lsp-language-id-configuration '(solidity-ts-mode . "solidity")))

;; The Nomic Foundation language server emits `custom/file-indexed' status
;; notifications that lsp-mode does not understand and therefore spams as
;; warnings. Swallow them on the registered solidity client.
(with-eval-after-load 'lsp-solidity
  (when-let* ((client (gethash 'solidity lsp-clients)))
    (puthash "custom/file-indexed" #'ignore
             (lsp--client-notification-handlers client))))

(add-hook 'solidity-ts-mode-hook #'lsp-deferred)

;;
;;; Formatter (prettier + prettier-plugin-solidity)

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

(after! format
  (if (not (executable-find "npx"))
      (message "[doom] npx not found; prettier-solidity formatter not configured.")
    (unless my/prettier-solidity-plugin-path
      (message "[doom] prettier-plugin-solidity not found in known global paths; using plain prettier."))
    (set-formatter! 'prettier-solidity
      (if my/prettier-solidity-plugin-path
          `("npx" "prettier" "--stdin-filepath" filepath "--plugin"
            ,my/prettier-solidity-plugin-path)
        '("npx" "prettier" "--stdin-filepath" filepath))
      :modes '(solidity-ts-mode))))
