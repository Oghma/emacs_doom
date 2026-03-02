;;; +bindings.el -*- lexical-binding: t; -*-

(map!
 "C-x b"       #'persp-switch-to-buffer
 "C-x C-b"     #'switch-to-buffer
 "C-x B"       #'ibuffer-list-buffers

 (:when (modulep! :completion vertico)
   "C-s"         #'consult-line
   "C-r"         #'vertico-repeat)

 "C-z"   #'undo-fu-only-undo
 "C-S-z" #'undo-fu-only-redo

 "C-x g"   #'magit-status
 "C-x v t" #'git-timemachine

 "C-c <left>"  #'winner-undo
 "C-c <right>" #'winner-redo

 (:prefix "C-c p"
   "f" #'project-find-file
   "p" #'project-switch-project
   "b" #'project-switch-to-buffer
   "d" #'project-dired
   "s" #'consult-ripgrep)

 "C-`" #'+vterm/toggle

 "<f8>"  #'=calendar

 (:prefix "C-c c"
  "c" #'org-capture
  "t" #'my/org-capture-work-todo
  "n" #'my/org-capture-work-next
  "s" #'my/org-capture-work-start
  "w" #'my/org-capture-work-waiting
  "p" #'my/org-capture-personal-todo
  "P" #'my/org-capture-personal-start
  "C" #'my/org-capture-call
  "m" #'my/org-capture-meeting
  "j" #'my/org-capture-journal
  "D" #'my/org-capture-daily-standup
  "N" #'my/org-capture-note
  "i" #'org-clock-in
  "o" #'org-clock-out
  "r" #'org-clock-report
  "d" #'org-clock-display)

 (:prefix "C-c a"
  "a" #'org-agenda
  "d" #'my/org-agenda-daily-focus
  "w" #'my/org-agenda-weekly-planning
  "p" #'my/org-agenda-project-dashboard
  "r" #'my/org-agenda-review-queue
  "s" #'my/org-agenda-stellar-projects
  "z" #'my/org-agenda-research-work)

 (:prefix "C-c t"
  "t" #'org-todo
  "p" #'org-priority
  "e" #'org-set-effort
  "d" #'org-deadline
  "s" #'org-schedule
  "D" #'my/move-current-done-to-done-section
  "M-d" #'my/move-done-to-done-section)

 (:prefix "C-c n"
  "n" #'org-next-visible-heading
  "p" #'org-previous-visible-heading
  "u" #'outline-up-heading
  "f" #'outline-forward-same-level
  "b" #'outline-backward-same-level)

 (:prefix "C-c f"
  "a" #'org-agenda
  "t" #'org-todo-list
  "r" #'org-refile
  "A" #'org-archive-subtree))
