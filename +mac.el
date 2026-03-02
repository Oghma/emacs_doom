;;; +mac.el -*- lexical-binding: t; -*-

(when (featurep :system 'macos)
  (setq mac-command-modifier 'meta
        mac-option-modifier  'super))
