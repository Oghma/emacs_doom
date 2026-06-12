;;; +bindings.el -*- lexical-binding: t; -*-

(map!
 :desc "Persp buffer"    "C-x b"       #'persp-switch-to-buffer
 :desc "Switch buffer"   "C-x C-b"     #'switch-to-buffer
 :desc "IBuffer"         "C-x B"       #'ibuffer-list-buffers

 (:when (modulep! :completion vertico)
   :desc "Search line"   "C-s"         #'consult-line
   :desc "Repeat search" "C-r"         #'vertico-repeat)

 :desc "Undo"            "C-z"   #'undo-fu-only-undo
 :desc "Redo"            "C-S-z" #'undo-fu-only-redo

 :desc "Magit status"    "C-x g"   #'magit-status
 :desc "Time machine"    "C-x v t" #'git-timemachine

 :desc "Winner undo"     "C-c <left>"  #'winner-undo
 :desc "Winner redo"     "C-c <right>" #'winner-redo

 (:prefix ("C-c p" . "project")
  :desc "Find file"      "f" #'project-find-file
  :desc "Switch project"  "p" #'project-switch-project
  :desc "Switch buffer"   "b" #'project-switch-to-buffer
  :desc "Dired"           "d" #'project-dired
  :desc "Ripgrep"         "s" #'consult-ripgrep)

 :desc "Toggle ghostel"  "C-`" #'ghostel-other

 :desc "Calendar"        "<f8>"  #'=calendar

 (:prefix ("C-c c" . "capture")
  :desc "Capture"         "c" #'org-capture
  :desc "Work TODO"       "t" (cmd!! #'org-capture nil "wt")
  :desc "Work Next"       "n" (cmd!! #'org-capture nil "wn")
  :desc "Work Start"      "s" (cmd!! #'org-capture nil "ws")
  :desc "Work Waiting"    "w" (cmd!! #'org-capture nil "ww")
  :desc "Personal TODO"   "p" (cmd!! #'org-capture nil "pt")
  :desc "Personal Start"  "P" (cmd!! #'org-capture nil "ps")
  :desc "Call"            "C" (cmd!! #'org-capture nil "C")
  :desc "Meeting"         "m" (cmd!! #'org-capture nil "m")
  :desc "Journal"         "j" (cmd!! #'org-capture nil "j")
  :desc "Daily Standup"   "D" (cmd!! #'org-capture nil "D")
  :desc "Note"            "N" (cmd!! #'org-capture nil "N")
  :desc "Clock in"        "i" #'org-clock-in
  :desc "Clock out"       "o" #'org-clock-out
  :desc "Clock report"    "r" #'org-clock-report
  :desc "Clock display"   "d" #'org-clock-display)

 (:prefix ("C-c a" . "agenda")
  :desc "Agenda"          "a" #'org-agenda
  :desc "Daily focus"     "d" (cmd!! #'org-agenda nil "d")
  :desc "Weekly plan"     "w" (cmd!! #'org-agenda nil "w")
  :desc "Projects"        "p" (cmd!! #'org-agenda nil "p")
  :desc "Review"          "r" (cmd!! #'org-agenda nil "r")
  :desc "Stellar"         "s" (cmd!! #'org-agenda nil "s")
  :desc "Research"        "z" (cmd!! #'org-agenda nil "z"))

 (:prefix ("C-c t" . "task")
  :desc "Set TODO"        "t" #'org-todo
  :desc "Set priority"    "p" #'org-priority
  :desc "Set effort"      "e" #'org-set-effort
  :desc "Set deadline"    "d" #'org-deadline
  :desc "Schedule"        "s" #'org-schedule
  :desc "Move done"       "D" #'my/move-current-done-to-done-section
  :desc "Move all done"   "M-d" #'my/move-done-to-done-section)

 (:prefix ("C-c n" . "navigate")
  :desc "Next heading"    "n" #'org-next-visible-heading
  :desc "Prev heading"    "p" #'org-previous-visible-heading
  :desc "Up heading"      "u" #'outline-up-heading
  :desc "Forward level"   "f" #'outline-forward-same-level
  :desc "Backward level"  "b" #'outline-backward-same-level)

 (:prefix ("C-c f" . "file/org")
  :desc "Agenda"          "a" #'org-agenda
  :desc "TODO list"       "t" #'org-todo-list
  :desc "Refile"          "r" #'org-refile
  :desc "Archive"         "A" #'org-archive-subtree))
