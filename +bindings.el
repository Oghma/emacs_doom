;;; +bindings.el -*- lexical-binding: t; -*-

(map!
 ;; Buffer related bindings
 "C-x b"       #'persp-switch-to-buffer
 "C-x C-b"     #'switch-to-buffer
 "C-x B"       #'ibuffer-list-buffers

 ;; Search
 (:when (modulep! :completion vertico)
   "C-s"         #'consult-line
   "C-r"         #'vertico-repeat)

 ;; Undo
 "C-z"   #'undo-fu-only-undo
 "C-S-z" #'undo-fu-only-redo

 ;; File operations
 "C-x C-f" #'find-file

 ;; Git operations
 "C-x g"   #'magit-status
 "C-x v t" #'git-timemachine

 ;; Navigation
 "M-g g"   #'goto-line
 "M-g M-g" #'goto-line

 ;; Window management (ensure Emacs defaults work)
 "C-x o"   #'other-window
 "C-x 0"   #'delete-window
 "C-x 1"   #'delete-other-windows
 "C-x 2"   #'split-window-below
 "C-x 3"   #'split-window-right

 ;; Winner mode (undo/redo window configurations)
 "C-c <left>"  #'winner-undo
 "C-c <right>" #'winner-redo

 ;; Project commands
 (:prefix "C-c p"
   "f" #'project-find-file
   "p" #'project-switch-project
   "b" #'project-switch-to-buffer
   "d" #'project-dired
   "s" #'consult-ripgrep)

 ;; Vterm toggle
 "C-`" #'+vterm/toggle

 ;; Calendar
 "<f8>"  #'=calendar)

;; Org mode bindings
(map!
 ;; Quick capture shortcuts
 "C-c c t" #'org-capture
 "C-c c n" #'org-capture
 "C-c c s" #'org-capture
 "C-c c w" #'org-capture
 "C-c c C" #'org-capture
 "C-c c m" #'org-capture
 "C-c c j" #'org-capture
 "C-c c D" #'org-capture

 ;; Agenda views
 (:prefix "C-c a"
   "a" #'org-agenda
   "d" #'org-agenda
   "w" #'org-agenda
   "p" #'org-agenda
   "r" #'org-agenda
   "s" #'org-agenda
   "z" #'org-agenda)

 ;; Clock management
 (:prefix "C-c c"
   "i" #'org-clock-in
   "o" #'org-clock-out
   "r" #'org-clock-report
   "d" #'org-clock-display)

 ;; Task management
 (:prefix "C-c t"
   "t" #'org-todo
   "p" #'org-priority
   "e" #'org-set-effort
   "d" #'org-deadline
   "s" #'org-schedule
   "D" #'my/move-current-done-to-done-section
   "M-d" #'my/move-done-to-done-section)

 ;; Quick navigation
 (:prefix "C-c n"
   "n" #'org-next-visible-heading
   "p" #'org-previous-visible-heading
   "u" #'outline-up-heading
   "f" #'outline-forward-same-level
   "b" #'outline-backward-same-level)

 ;; File operations
 (:prefix "C-c f"
   "a" #'org-agenda
   "t" #'org-todo-list
   "r" #'org-refile
   "A" #'org-archive-subtree))
