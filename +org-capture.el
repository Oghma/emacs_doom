;;; +org-capture.el -*- lexical-binding: t; -*-

(defun my/org-capture-template (key)
  "Run `org-capture' with template KEY."
  (org-capture nil key))

(defun my/org-capture-work-todo ()
  "Capture a work TODO."
  (interactive)
  (my/org-capture-template "wt"))

(defun my/org-capture-work-next ()
  "Capture a work NEXT action."
  (interactive)
  (my/org-capture-template "wn"))

(defun my/org-capture-work-start ()
  "Capture a work STRT task."
  (interactive)
  (my/org-capture-template "ws"))

(defun my/org-capture-work-waiting ()
  "Capture a work WAITING task."
  (interactive)
  (my/org-capture-template "ww"))

(defun my/org-capture-personal-todo ()
  "Capture a personal TODO."
  (interactive)
  (my/org-capture-template "pt"))

(defun my/org-capture-personal-start ()
  "Capture a personal STRT task."
  (interactive)
  (my/org-capture-template "ps"))

(defun my/org-capture-call ()
  "Capture a call log."
  (interactive)
  (my/org-capture-template "C"))

(defun my/org-capture-meeting ()
  "Capture a meeting."
  (interactive)
  (my/org-capture-template "m"))

(defun my/org-capture-journal ()
  "Capture a journal entry."
  (interactive)
  (my/org-capture-template "j"))

(defun my/org-capture-daily-standup ()
  "Capture a daily standup entry."
  (interactive)
  (my/org-capture-template "D"))

(defun my/org-capture-note ()
  "Capture a note."
  (interactive)
  (my/org-capture-template "N"))

(after! org
  (setq org-capture-templates
        `(;; Work templates
          ("w" "Work")
          ("wt" "Work TODO" entry
           (function (lambda () (my/goto-work-project-section "Inbox")))
           "*** TODO %? %^G
:PROPERTIES:
:EFFORT: %^{Effort|}
:END:"
           :empty-lines 1
           :jump-to-captured t)

          ("wn" "Work Next Action" entry
           (function (lambda () (my/goto-work-project-section "Inbox")))
           "*** NEXT %? %^G
:PROPERTIES:
:EFFORT: %^{Effort|}
:END:"
           :empty-lines 1
           :jump-to-captured t)

          ("ws" "Work Start Task" entry
           (function (lambda () (my/goto-work-project-section "In Progress")))
           "*** STRT %? %^G
:PROPERTIES:
:EFFORT: %^{Effort|}
:END:"
           :empty-lines 1
           :clock-in t
           :jump-to-captured t)

          ("ww" "Work Waiting" entry
           (function (lambda () (my/goto-work-project-section "Waiting")))
           "*** WAITING %? %^G
:PROPERTIES:
:EFFORT: %^{Effort|}
:END:
Waiting for: %^{Waiting for}"
           :empty-lines 1
           :jump-to-captured t)

          ;; Personal templates
          ("p" "Personal")
          ("pt" "Personal TODO" entry
           (function (lambda () (my/goto-personal-project-section "Inbox")))
           "*** TODO %? %^G
:PROPERTIES:
:EFFORT: %^{Effort|}
:END:"
           :empty-lines 1
           :jump-to-captured t)

          ("ps" "Personal Start Task" entry
           (function (lambda () (my/goto-personal-project-section "In Progress")))
           "*** STRT %? %^G
:PROPERTIES:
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
%U
%?"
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
%U
%?"
           :empty-lines 1))))
