;;; +org-capture.el -*- lexical-binding: t; -*-

(after! org
  (setq org-capture-templates
        `(;; Work templates
          ("w" "Work")
          ("wt" "Work TODO" entry
           (function (lambda () (my/goto-work-todo-section "Inbox")))
           "** TODO %? %^G
:PROPERTIES:
:ProjectID: %(or my/selected-project-id \"\")
:EFFORT: %^{Effort|}
:END:"
           :empty-lines 1
           :jump-to-captured t)

          ("wn" "Work Next Action" entry
           (function (lambda () (my/goto-work-todo-section "Inbox")))
           "** NEXT %? %^G
:PROPERTIES:
:ProjectID: %(or my/selected-project-id \"\")
:EFFORT: %^{Effort|}
:END:"
           :empty-lines 1
           :jump-to-captured t)

          ("ws" "Work Start Task" entry
           (function (lambda () (my/goto-work-todo-section "Starting")))
           "** STRT %? %^G
:PROPERTIES:
:ProjectID: %(or my/selected-project-id \"\")
:EFFORT: %^{Effort|}
:END:"
           :empty-lines 1
           :clock-in t
           :jump-to-captured t)

          ("ww" "Work Waiting" entry
           (function (lambda () (my/goto-work-todo-section "Inbox")))
           "** WAITING %? %^G
:PROPERTIES:
:ProjectID: %(or my/selected-project-id \"\")
:EFFORT: %^{Effort|}
:END:
Waiting for: %^{Waiting for}"
           :empty-lines 1
           :jump-to-captured t)

          ;; Personal templates
          ("p" "Personal")
          ("pt" "Personal TODO" entry
           (function (lambda () (my/goto-personal-todo-section "Inbox")))
           "** TODO %? %^G
:PROPERTIES:
:ProjectID: %(or my/selected-project-id \"\")
:EFFORT: %^{Effort|}
:END:"
           :empty-lines 1
           :jump-to-captured t)

          ("ps" "Personal Start Task" entry
           (function (lambda () (my/goto-personal-todo-section "Starting")))
           "** STRT %? %^G
:PROPERTIES:
:ProjectID: %(or my/selected-project-id \"\")
:EFFORT: %^{Effort|}
:END:"
           :empty-lines 1
           :clock-in t
           :jump-to-captured t)

          ;; Communication templates
          ("C" "Call" entry
           (file ,(expand-file-name "calls.org" org-directory))
           "* [%<%Y-%m-%d>] %^{Title} %^G
:PROPERTIES:
:ProjectID: %(my/prompt-project-id)
:END:
- Attendees: %^{Attendees}
- Duration: %^{Duration}
- %?"
           :empty-lines 1)

          ("m" "Meeting" entry
           (file ,(expand-file-name "calls.org" org-directory))
           "* MEETING with %^{Who} :MEETING:
:PROPERTIES:
:ProjectID: %(my/prompt-project-id)
:END:
%U
- Attendees: %^{Attendees}
- Duration: %^{Duration}
- Agenda: %^{Agenda}
- Outcomes: %^{Outcomes}
- Action Items:
  - [ ] %^{Action Item 1}
  - [ ] %^{Action Item 2}
%?"
           :empty-lines 1)

          ;; Documentation templates
          ("j" "Journal" entry
           (file+olp+datetree ,(expand-file-name "journal.org" org-directory))
           "* %?
:PROPERTIES:
:ProjectID: %(my/prompt-project-id)
:END:
%U"
           :empty-lines 1)

          ("D" "Daily Standup" entry
           (file+olp+datetree ,(expand-file-name "journal.org" org-directory))
           "* Daily Standup - %<%Y-%m-%d %A>
:PROPERTIES:
:ProjectID: %(my/prompt-project-id)
:END:
%U

** What I did yesterday:
- %?

** What I'll do today:
- %^{Today's tasks}

** Blockers/Challenges:
- %^{Blockers}

** Energy Level: %^{Energy Level|High|Medium|Low}
** Focus Quality: %^{Focus Quality|Excellent|Good|Fair|Poor}"
           :empty-lines 1)

          ("N" "Note" entry
           (file+olp ,(expand-file-name "todo.org" org-directory) "Notes" "Ideas")
           "* %? :NOTE:
:PROPERTIES:
:ProjectID: %(my/prompt-project-id)
:END:
%U"
           :empty-lines 1))))
