;;; ~/.doom.d/+org.el -*- lexical-binding: t; -*-
;;;
;;; Org-mode configuration and custom functions
;;;
;;; This file contains:
;;; - Project management functions (ProjectID handling)
;;; - Custom dynamic blocks (billing-summary)
;;; - Org capture templates
;;; - Agenda configuration
;;; - Holiday settings

;;; ============================================================================
;;; PROJECT MANAGEMENT
;;; ============================================================================

(defun my/get-project-ids ()
  "Extract all unique ProjectID property values from org agenda files.
Returns a sorted list of project IDs."
  (let ((project-ids '()))
    (org-map-entries
     (lambda ()
       (when-let ((id (org-entry-get nil "ProjectID")))
         (push id project-ids)))
     nil 'agenda)
    (delete-dups (sort project-ids #'string<))))

(defun my/prompt-project-id ()
  "Prompt for a ProjectID with completion from existing ProjectIDs.
Used in capture templates to assign ProjectID properties."
  (let ((project-ids (my/get-project-ids)))
    (completing-read "ProjectID: " project-ids nil nil)))

(defun my/get-projects-from-file (file)
  "Get all project names (headings with ProjectID property) from FILE.
FILE should be relative to `org-directory'.
Returns a list of project headings."
  (let ((projects '())
        (file-path (expand-file-name file org-directory)))
    (when (file-exists-p file-path)
      (with-current-buffer (find-file-noselect file-path)
        (org-map-entries
         (lambda ()
           (when (org-entry-get nil "ProjectID")
             (push (org-get-heading t t t t) projects)))
         nil 'file)))
    (nreverse projects)))

(defun my/get-work-projects ()
  "Get all projects from projects.org."
  (my/get-projects-from-file "projects.org"))

(defun my/get-personal-projects ()
  "Get all projects from personal.org."
  (my/get-projects-from-file "personal.org"))

;;; ----------------------------------------------------------------------------
;;; Project Navigation (for org-capture)
;;; ----------------------------------------------------------------------------

(defvar my/selected-project nil
  "Currently selected project for org-capture.")

(defvar my/selected-project-file nil
  "File containing the selected project.")

(defun my/prompt-and-select-project (file)
  "Prompt for project from FILE and store selection.
Sets `my/selected-project' and `my/selected-project-file' for later use.
Returns empty string for template expansion."
  (let* ((projects (my/get-projects-from-file file))
         (selected (completing-read "Select project: " projects nil t)))
    (setq my/selected-project selected
          my/selected-project-file file)
    ""))

(defun my/goto-project-section (section)
  "Navigate to SECTION under the selected project.
SECTION should be one of: Inbox, In Progress, Waiting, etc.
Creates the section if it doesn't exist.
Returns the marker position for org-capture."
  (let* ((file-path (expand-file-name my/selected-project-file org-directory))
         (buf (find-file-noselect file-path)))
    (set-buffer buf)
    (widen)
    (goto-char (point-min))
    ;; Find the project heading
    (unless (re-search-forward 
             (concat "^\\*\\s-+" (regexp-quote my/selected-project)) 
             nil t)
      (error "Project not found: %s" my/selected-project))
    ;; Find or create the section
    (let ((project-end (save-excursion (org-end-of-subtree t) (point))))
      (if (re-search-forward 
           (concat "^\\*\\*\\s-+" (regexp-quote section) "\\s-*$") 
           project-end t)
          ;; Found the section
          (progn
            (end-of-line)
            (point-marker))
        ;; Section doesn't exist, create it
        (goto-char project-end)
        (insert "\n** " section "\n")
        (forward-line -1)
        (end-of-line)
        (point-marker)))))

(defun my/goto-work-project-section (section)
  "Prompt for work project and navigate to SECTION."
  (my/prompt-and-select-project "projects.org")
  (my/goto-project-section section))

(defun my/goto-personal-project-section (section)
  "Prompt for personal project and navigate to SECTION."
  (my/prompt-and-select-project "personal.org")
  (my/goto-project-section section))

;;; ----------------------------------------------------------------------------
;;; Move DONE Tasks to Done Section
;;; ----------------------------------------------------------------------------

(defun my/move-done-to-done-section ()
  "Move all DONE/CANCELLED tasks from Inbox and In Progress to Done section.
Works within the current project hierarchy."
  (interactive)
  (save-excursion
    (widen)
    (goto-char (point-min))
    (let ((count 0))
      ;; Find all level-1 headings (projects)
      (while (re-search-forward "^\\* " nil t)
        (let* ((project-start (line-beginning-position))
               (project-end (save-excursion (org-end-of-subtree t) (point)))
               (project-name (org-get-heading t t t t)))
          ;; Process Inbox and In Progress sections within this project
          (goto-char project-start)
          (while (re-search-forward "^\\*\\* \\(Inbox\\|In Progress\\)\\s-*$" project-end t)
            (let* ((section-start (point))
                   (section-end (save-excursion 
                                  (if (re-search-forward "^\\*\\{1,2\\} " project-end t)
                                      (line-beginning-position)
                                    project-end))))
              ;; Find DONE/CANCELLED tasks in this section
              (goto-char section-start)
              (while (re-search-forward "^\\*\\*\\* \\(DONE\\|CANCELLED\\) " section-end t)
                (let* ((task-start (line-beginning-position))
                       (task-end (save-excursion (org-end-of-subtree t) (point)))
                       (task-text (buffer-substring-no-properties task-start task-end)))
                  ;; Delete the task from current location
                  (delete-region task-start task-end)
                  ;; Find or create Done section
                  (save-excursion
                    (goto-char project-start)
                    (let ((done-pos (if (re-search-forward "^\\*\\* Done\\s-*$" project-end t)
                                        (progn (end-of-line) (point))
                                      ;; Create Done section if it doesn't exist
                                      (goto-char project-end)
                                      (insert "\n** Done\n")
                                      (forward-line -1)
                                      (end-of-line)
                                      (point))))
                      (goto-char done-pos)
                      (insert "\n" task-text)
                      (setq count (1+ count))
                      ;; Adjust section-end since we deleted text
                      (setq section-end (- section-end (length task-text)))))
                  ;; Reset to section start to continue searching
                  (goto-char section-start)))))
          ;; Move to next project
          (goto-char project-end)))
      (message "Moved %d task%s to Done section" count (if (= count 1) "" "s")))))

(defun my/move-current-done-to-done-section ()
  "Move current task to Done section if it's marked DONE/CANCELLED.
Only works if task is in Inbox or In Progress section."
  (interactive)
  (save-excursion
    (org-back-to-heading t)
    (let ((task-state (org-get-todo-state)))
      (unless (or (string= task-state "DONE") (string= task-state "CANCELLED"))
        (user-error "Current task is not DONE or CANCELLED"))
      ;; Check if we're in Inbox or In Progress
      (let* ((section-heading (save-excursion
                                (org-up-heading-safe)
                                (org-get-heading t t t t))))
        (unless (or (string= section-heading "Inbox") 
                    (string= section-heading "In Progress"))
          (user-error "Current task is not in Inbox or In Progress section"))
        ;; Get the task content
        (org-back-to-heading t)
        (let* ((task-start (point))
               (task-end (save-excursion (org-end-of-subtree t) (point)))
               (task-text (buffer-substring-no-properties task-start task-end))
               (project-start (save-excursion 
                                (while (> (org-current-level) 1)
                                  (org-up-heading-safe))
                                (point)))
               (project-end (save-excursion
                              (goto-char project-start)
                              (org-end-of-subtree t)
                              (point))))
          ;; Delete task
          (delete-region task-start task-end)
          ;; Find or create Done section
          (goto-char project-start)
          (let ((done-pos (if (re-search-forward "^\\*\\* Done\\s-*$" project-end t)
                              (progn (end-of-line) (point))
                            ;; Create Done section
                            (goto-char project-end)
                            (insert "\n** Done\n")
                            (forward-line -1)
                            (end-of-line)
                            (point))))
            (goto-char done-pos)
            (insert "\n" task-text)
            (message "Moved task to Done section")))))))

;;; ============================================================================
;;; TIME TRACKING & BILLING HELPERS
;;; ============================================================================

(require 'org)
(require 'org-clock)

;;; ============================================================================
;;; ORG-MODE CORE CONFIGURATION
;;; ============================================================================

(after! org
  ;; Directory setup
  (setq org-directory "~/Documents/Org/Agenda/")
  (unless (file-directory-p org-directory)
    (make-directory org-directory t))

  ;; Set agenda files
  (setq org-agenda-files (list org-directory))

  ;;; --------------------------------------------------------------------------
  ;;; TODO Keywords and Workflow
  ;;; --------------------------------------------------------------------------

  (setq org-todo-keywords
        '((sequence "TODO(t)" 
                    "NEXT(n)" 
                    "STRT(s)" 
                    "WAITING(w)" 
                    "BLOCKED(b)" 
                    "|" 
                    "DONE(d)" 
                    "CANCELLED(c)")))

  (setq org-todo-keyword-faces
        '(("TODO"      . org-todo)
          ("NEXT"      . org-todo)
          ("STRT"      . org-todo)
          ("WAITING"   . org-warning)
          ("BLOCKED"   . org-warning)
          ("DONE"      . org-done)
          ("CANCELLED" . org-done)))

  ;;; --------------------------------------------------------------------------
  ;;; Capture Templates
  ;;; --------------------------------------------------------------------------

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
           :empty-lines 1)))

  ;;; --------------------------------------------------------------------------
  ;;; Refile Configuration
  ;;; --------------------------------------------------------------------------

  (setq org-refile-targets '((org-agenda-files :maxlevel . 3))
        org-refile-use-outline-path 'file
        org-outline-path-complete-in-steps nil
        org-refile-allow-creating-parent-nodes 'confirm)

  ;;; --------------------------------------------------------------------------
  ;;; Archive Configuration
  ;;; --------------------------------------------------------------------------

  (setq org-archive-location "%s_archive::")

  ;;; --------------------------------------------------------------------------
  ;;; Clock Configuration
  ;;; --------------------------------------------------------------------------

  (setq org-clock-persist t
        org-clock-in-resume t
        org-clock-persist-query-resume nil
        org-clock-out-remove-zero-time-clocks t
        org-clock-report-include-clocking-task t)
  (org-clock-persistence-insinuate)

  ;;; --------------------------------------------------------------------------
  ;;; Agenda Configuration
  ;;; --------------------------------------------------------------------------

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

  ;;; --------------------------------------------------------------------------
  ;;; Popup Configuration
  ;;; --------------------------------------------------------------------------

  (set-popup-rule! "^\\*Org Agenda.*"
    :slot -1
    :size 100
    :side 'right
    :select t))

;;; ============================================================================
;;; CALENDAR & HOLIDAYS
;;; ============================================================================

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

;; Disable holidays we don't need
(setq holiday-bahai-holidays nil
      holiday-hebrew-holidays nil
      holiday-islamic-holidays nil
      holiday-oriental-holidays nil)

(setq calendar-date-style 'european)

;;; ============================================================================
;;; CUSTOM AGENDA VIEWS
;;; ============================================================================

(after! org-agenda
  (setq org-agenda-custom-commands
        '(("d" "Daily Focus"
           ((agenda "" ((org-agenda-span 'day)
                        (org-agenda-start-day nil)
                        (org-agenda-overriding-header "Today's Focus")))
            (todo "NEXT" ((org-agenda-overriding-header "Next Actions")))
            (todo "STRT" ((org-agenda-overriding-header "In Progress")))
            (tags "DEADLINE<=\"<+0d>\"" 
                  ((org-agenda-overriding-header "Due Today")))))
          
          ("w" "Weekly Planning"
           ((agenda "" ((org-agenda-span 'week)
                        (org-agenda-start-day "+1d")
                        (org-agenda-overriding-header "This Week")))
            (todo "TODO" ((org-agenda-overriding-header "Unscheduled Tasks")))
            (tags "DEADLINE<=\"<+7d>\"" 
                  ((org-agenda-overriding-header "Due This Week")))))
          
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

;;; ============================================================================
;;; ORG-SUPER-AGENDA
;;; ============================================================================

(use-package! org-super-agenda
  :commands (org-super-agenda-mode)
  :init 
  (advice-add #'org-super-agenda-mode :around #'doom-shut-up-a)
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

;; Enable org-super-agenda after org-agenda loads
(after! org-agenda
  (org-super-agenda-mode))

;;; ============================================================================
;;; UI ENHANCEMENTS
;;; ============================================================================

;; Org-modern: Fix visual glitches with +pretty
(after! org-modern
  ;; Use symbols that are widely supported to avoid missing glyph boxes
  (setq org-modern-star ["•" "◦" "▪" "▫" "▸" "▹" "▾" "▿"]
        org-modern-todo nil
        org-modern-tag nil
        org-modern-priority nil
        org-modern-checkbox nil))

;; Ultra-scroll: Smooth scrolling
(use-package! ultra-scroll
  :init
  (setq scroll-conservatively 3
        scroll-margin 0)
  :config
  (ultra-scroll-mode 1))

;;; +org.el ends here
