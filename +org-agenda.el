;;; +org-agenda.el -*- lexical-binding: t; -*-

(defun my/org-agenda-daily-focus ()
  "Open the Daily Focus agenda."
  (interactive)
  (org-agenda nil "d"))

(defun my/org-agenda-weekly-planning ()
  "Open the Weekly Planning agenda."
  (interactive)
  (org-agenda nil "w"))

(defun my/org-agenda-project-dashboard ()
  "Open the Project Dashboard agenda."
  (interactive)
  (org-agenda nil "p"))

(defun my/org-agenda-review-queue ()
  "Open the Review Queue agenda."
  (interactive)
  (org-agenda nil "r"))

(defun my/org-agenda-stellar-projects ()
  "Open the Stellar Projects agenda."
  (interactive)
  (org-agenda nil "s"))

(defun my/org-agenda-research-work ()
  "Open the Research Work agenda."
  (interactive)
  (org-agenda nil "z"))

(after! org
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

  (set-popup-rule! "^\\*Org Agenda.*"
    :slot -1
    :size 100
    :side 'right
    :select t))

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

(after! org-agenda
  (org-super-agenda-mode))
