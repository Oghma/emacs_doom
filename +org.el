;;; ~/.doom.d/+org.el -*- lexical-binding: t; -*-

;; Function to get all existing ProjectIDs from org files
(defun my/get-project-ids ()
  "Extract all unique ProjectID property values from org agenda files."
  (let ((project-ids '()))
    (org-map-entries
     (lambda ()
       (when-let ((id (org-entry-get nil "ProjectID")))
         (push id project-ids)))
     nil 'agenda)
    (delete-dups (sort project-ids #'string<))))

;; Function to prompt for ProjectID with completion
(defun my/prompt-project-id ()
  "Prompt for a ProjectID with completion from existing ProjectIDs."
  (let ((project-ids (my/get-project-ids)))
    (completing-read "ProjectID: " project-ids nil nil)))

;; Org related configuration
(after! org
  (setq org-directory "~/Documents/Org/Agenda/")
  (unless (file-directory-p org-directory)
    (make-directory org-directory t))

  ;; Set agenda files
  (setq org-agenda-files (list org-directory))

  ;; Enhanced TODO keywords
  (setq org-todo-keywords
        '((sequence "TODO(t)" "NEXT(n)" "STRT(s)" "WAITING(w)" "BLOCKED(b)" "|" "DONE(d)" "CANCELLED(c)")))
  
  ;; TODO keyword faces
  (setq org-todo-keyword-faces
        '(("TODO" . org-todo)
          ("NEXT" . org-todo)
          ("STRT" . org-todo)
          ("WAITING" . org-warning)
          ("BLOCKED" . org-warning)
          ("DONE" . org-done)
          ("CANCELLED" . org-done)))

  ;; Enhanced capture templates
  (setq org-capture-templates
        `(("C" "Call" entry
           (file ,(expand-file-name "calls.org" org-directory))
           "* [%<%Y-%m-%d>] %^{Title} %^G
:PROPERTIES:
:ProjectID: %(my/prompt-project-id)
:END:
- Attendees: %^{Attendees}
- Duration: %^{Duration}
- %?"
           :empty-lines 1)
          ("t" "TODO" entry
           (file+olp ,(expand-file-name "todo.org" org-directory) "Tasks" "Inbox")
           "* TODO %?
:PROPERTIES:
:ProjectID: %(my/prompt-project-id)
:EFFORT: %^{Effort|}
:END:
%^G
%?"
           :empty-lines 1)
          ("n" "Next Action" entry
           (file+olp ,(expand-file-name "todo.org" org-directory) "Tasks" "Inbox")
           "* NEXT %?
:PROPERTIES:
:ProjectID: %(my/prompt-project-id)
:EFFORT: %^{Effort|}
:END:
%^G
%?"
           :empty-lines 1)
          ("s" "Start Task" entry
           (file+olp ,(expand-file-name "todo.org" org-directory) "Tasks" "In Progress")
           "* STRT %?
:PROPERTIES:
:ProjectID: %(my/prompt-project-id)
:EFFORT: %^{Effort|}
:END:
%^G
%?"
           :empty-lines 1
           :clock-in t)
          ("w" "Waiting" entry
           (file+olp ,(expand-file-name "todo.org" org-directory) "Tasks" "Waiting")
           "* WAITING %?
:PROPERTIES:
:ProjectID: %(my/prompt-project-id)
:EFFORT: %^{Effort|}
:END:
%^G
Waiting for: %^{Waiting for}
%?"
           :empty-lines 1)
          ("N" "Note" entry
           (file+olp ,(expand-file-name "todo.org" org-directory) "Notes" "Ideas")
           "* %? :NOTE:
:PROPERTIES:
:ProjectID: %(my/prompt-project-id)
:END:
%U
%?"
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
           :empty-lines 1)))

  ;; Refile configuration
  (setq org-refile-targets '((org-agenda-files :maxlevel . 3))
        org-refile-use-outline-path 'file
        org-outline-path-complete-in-steps nil
        org-refile-allow-creating-parent-nodes 'confirm)

  ;; Archive configuration
  (setq org-archive-location "%s_archive::")

  ;; Clock configuration
  (setq org-clock-persist t
        org-clock-in-resume t
        org-clock-persist-query-resume nil
        org-clock-out-remove-zero-time-clocks t
        org-clock-report-include-clocking-task t)
  (org-clock-persistence-insinuate)

  ;; Agenda configuration
  (setq org-agenda-block-separator ""
        org-agenda-compact-blocks t
        org-agenda-dim-blocked-tasks nil
        org-agenda-inhibit-startup t
        org-agenda-log-mode-items '(closed clock)
        org-agenda-overriding-header ""
        org-agenda-restore-windows-after-quit t
        org-agenda-skip-deadline-if-done t
        org-agenda-skip-deadline-prewarning-if-scheduled t
        org-agenda-sorting-strategy '((agenda time-up priority-down category-keep)
                                      (todo   priority-down category-keep)
                                      (tags   priority-down category-keep)
                                      (search category-keep))
        org-agenda-span 'day
        org-agenda-start-day nil
        org-agenda-start-with-log-mode t
        org-agenda-sticky nil
        org-agenda-tags-column 'auto
        org-agenda-use-tag-inheritance nil
        org-agenda-include-diary t)

  ;; Show agenda as popup
  (set-popup-rule! "^\\*Org Agenda.*"
    :slot -1
    :size 100
    :side 'right
    :select t))

;; Holidays configuration
(setq holiday-general-holidays
      '((holiday-fixed 1 1 "Capodanno")
        (holiday-fixed 5 1 "1 Maggio")
        (holiday-fixed 4 25 "Liberazione")
        (holiday-fixed 6 2 "Festa Repubblica")))

(setq holiday-christian-holidays
      '((holiday-fixed 12 8 "Immacolata Concezione")
        (holiday-fixed 12 25 "Natale")
        (holiday-fixed 12 26 "Santo Stefano")
        (holiday-fixed 1 6 "Epifania")
        (holiday-easter-etc -52 "Giovedì grasso")
        (holiday-easter-etc -47 "Martedì grasso")
        (holiday-easter-etc  -2 "Venerdì Santo")
        (holiday-easter-etc   0 "Pasqua")
        (holiday-easter-etc  +1 "Lunedì Pasqua")
        (holiday-fixed 8 15 "Assunzione di Maria")
        (holiday-fixed 11 1 "Ognissanti")))

(setq holiday-bahai-holidays nil
      holiday-hebrew-holidays nil
      holiday-islamic-holidays nil
      holiday-oriental-holidays nil)

(setq calendar-date-style 'european)

;; Custom agenda views
(after! org-agenda
  ;; Define custom agenda views
  (setq org-agenda-custom-commands
        '(("d" "Daily Focus"
           ((agenda "" ((org-agenda-span 'day)
                        (org-agenda-start-day nil)
                        (org-agenda-overriding-header "Today's Focus")))
            (todo "NEXT" ((org-agenda-overriding-header "Next Actions")))
            (todo "STRT" ((org-agenda-overriding-header "In Progress")))
            (tags "DEADLINE<=\"<+0d>\"" ((org-agenda-overriding-header "Due Today")))))
          
          ("w" "Weekly Planning"
           ((agenda "" ((org-agenda-span 'week)
                        (org-agenda-start-day "+1d")
                        (org-agenda-overriding-header "This Week")))
            (todo "TODO" ((org-agenda-overriding-header "Unscheduled Tasks")))
            (tags "DEADLINE<=\"<+7d>\"" ((org-agenda-overriding-header "Due This Week")))))
          
          ("p" "Project Dashboard"
           ((tags "ProjectID" ((org-agenda-overriding-header "Active Projects")))
            (todo "STRT" ((org-agenda-overriding-header "In Progress")))
            (todo "WAITING" ((org-agenda-overriding-header "Waiting/Blocked")))))
          
          ("r" "Review Queue"
           ((todo "TODO" ((org-agenda-overriding-header "Unscheduled Tasks")))
            (todo "WAITING" ((org-agenda-overriding-header "Waiting for Others")))
            (todo "BLOCKED" ((org-agenda-overriding-header "Blocked Tasks")))))
          
          ("s" "Stellar Projects"
           ((tags "stellar" ((org-agenda-overriding-header "Stellar Work")))))
          
          ("z" "Research Work"
           ((tags "research" ((org-agenda-overriding-header "Research Tasks"))))))))

;; Org-super-agenda configuration
(use-package! org-super-agenda
  :commands (org-super-agenda-mode)
  :init (advice-add #'org-super-agenda-mode :around #'doom-shut-up-a)
  :config
  (setq org-super-agenda-groups
        '((:name "Log\n"
                 :log t)
          (:name "Birthdays\n"
                 :category "Birthdays")
          (:name "Schedule\n"
                 :time-grid t)
          (:name "Today\n"
                 :scheduled today
                 :deadline today)
          (:name "Habits\n"
                 :habit t)
          (:name "Overdue\n"
                 :scheduled past
                 :deadline past)
          (:name "Due soon\n"
                 :deadline future)
          (:name "Next Actions\n"
                 :todo "NEXT")
          (:name "In Progress\n"
                 :todo "STRT")
          (:name "Waiting\n"
                 :todo ("WAITING" "BLOCKED"))
          (:name "Scheduled earlier\n"
                 :scheduled past)
          (:name "All TODOs\n"
                 :todo ("TODO" "[ ]")))))

;; Enable org-super-agenda
(after! org-agenda
  (org-super-agenda-mode))

;; Org-modern configuration (fix for +pretty visual glitches)
(after! org-modern
  ;; Disable org-modern's TODO and tag styling to prevent visual conflicts
  (setq org-modern-todo nil
        org-modern-tag nil
        org-modern-priority nil
        org-modern-checkbox nil))

;; Ultra-scroll configuration for smooth scrolling
(use-package! ultra-scroll
  :init
  (setq scroll-conservatively 3 ; or whatever value you prefer, since v0.4
        scroll-margin 0)        ; important: scroll-margin>0 not yet supported
  :config
  (ultra-scroll-mode 1))
