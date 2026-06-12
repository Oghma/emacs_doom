;;; +forge-ai.el -*- lexical-binding: t; -*-

;; Doom glue for forge-ai 0.2.0: keybindings, JSON backend, popup rules.

(use-package! forge-ai
  :commands (forge-ai-start forge-ai-dashboard forge-ai-dispatch)
  :init
  (map! (:prefix "C-c i"
         "d" #'forge-ai-dashboard
         "i" #'forge-ai-start
         "I" #'forge-ai-start-choose
         "s" #'forge-ai-switch
         "k" #'forge-ai-kill
         "p" #'forge-ai-send-prompt
         "r" #'forge-ai-dispatch-region))
  :config
  ;; Usa il JSON backend al posto di vterm
  (require 'forge-ai-backend-json)
  (forge-ai-register-agent-type
   (make-forge-ai-agent-type
    :name "Claude Code"
    :backend (make-forge-ai-backend-json)
    :command "claude"
    :icon "C"))

  ;; Doom popup rules
  (set-popup-rule! "^\\*forge-ai\\*$" :side 'bottom :size 0.4 :select t :quit 'current)
  (set-popup-rule! "^\\*forge-ai-view:" :side 'right :size 0.5 :select t :quit nil :ttl nil))
