;;; +org-projects.el -*- lexical-binding: t; -*-

(defconst my/org-project-inbox-sections '("Inbox" "In Progress")
  "Sections whose done tasks are moved into the Done section.")

(defconst my/org-project-inbox-sections-regexp
  (concat "^\\*\\* \\(" (regexp-opt my/org-project-inbox-sections) "\\)\\s-*$")
  "Regex matching second-level inbox sections in a project.")

(defvar my/selected-project nil
  "Currently selected project for org-capture.")

(defvar my/selected-project-file nil
  "File containing the selected project.")

(defun my/get-project-ids ()
  "Extract all unique ProjectID property values from org agenda files.
Returns a sorted list of project IDs."
  (let ((project-ids '()))
    (org-map-entries
     (lambda ()
       (when-let ((id (org-entry-get nil "ProjectID")))
         (push id project-ids)))
     nil
     'agenda)
    (delete-dups (sort project-ids #'string<))))

(defun my/prompt-project-id ()
  "Prompt for a ProjectID with completion from existing ProjectIDs."
  (let ((project-ids (my/get-project-ids)))
    (completing-read "ProjectID: " project-ids nil nil)))

(defun my/get-projects-from-file (file)
  "Get project headings with ProjectID properties from FILE.
FILE should be relative to `org-directory'."
  (let ((projects '())
        (file-path (expand-file-name file org-directory)))
    (when (file-exists-p file-path)
      (with-current-buffer (find-file-noselect file-path)
        (org-map-entries
         (lambda ()
           (when (org-entry-get nil "ProjectID")
             (push (org-get-heading t t t t) projects)))
         nil
         'file)))
    (nreverse projects)))

(defun my/get-work-projects ()
  "Get all projects from projects.org."
  (my/get-projects-from-file "projects.org"))

(defun my/get-personal-projects ()
  "Get all projects from personal.org."
  (my/get-projects-from-file "personal.org"))

(defun my/prompt-and-select-project (file)
  "Prompt for a project from FILE and store the selection.
Returns an empty string for template expansion."
  (let* ((projects (my/get-projects-from-file file))
         (selected (completing-read "Select project: " projects nil t)))
    (setq my/selected-project selected
          my/selected-project-file file)
    ""))

(defun my/goto-project-section (section)
  "Navigate to SECTION under the selected project.
Creates SECTION if needed and returns the insertion marker for org-capture."
  (unless (and my/selected-project my/selected-project-file)
    (user-error "No project selected for capture"))
  (let* ((file-path (expand-file-name my/selected-project-file org-directory))
         (buf (find-file-noselect file-path)))
    (set-buffer buf)
    (widen)
    (goto-char (point-min))
    (unless (re-search-forward
             (concat "^\\*\\s-+" (regexp-quote my/selected-project))
             nil t)
      (error "Project not found: %s" my/selected-project))
    (let ((project-end (save-excursion (org-end-of-subtree t) (point))))
      (if (re-search-forward
           (concat "^\\*\\*\\s-+" (regexp-quote section) "\\s-*$")
           project-end t)
          (progn
            (end-of-line)
            (point-marker))
        (goto-char project-end)
        (insert "\n** " section "\n")
        (forward-line -1)
        (end-of-line)
        (point-marker)))))

(defun my/goto-work-project-section (section)
  "Prompt for a work project and navigate to SECTION."
  (my/prompt-and-select-project "projects.org")
  (my/goto-project-section section))

(defun my/goto-personal-project-section (section)
  "Prompt for a personal project and navigate to SECTION."
  (my/prompt-and-select-project "personal.org")
  (my/goto-project-section section))

(defun my/org--goto-project-done-section (project-start project-end)
  "Go to Done section under project and return insertion point."
  (goto-char project-start)
  (if (re-search-forward "^\\*\\* Done\\s-*$" project-end t)
      (progn (end-of-line) (point))
    (goto-char project-end)
    (insert "\n** Done\n")
    (forward-line -1)
    (end-of-line)
    (point)))

(defun my/move-done-to-done-section ()
  "Move DONE/CANCELLED tasks from Inbox and In Progress sections to Done."
  (interactive)
  (unless (derived-mode-p 'org-mode)
    (user-error "This command only works in org-mode"))
  (save-excursion
    (widen)
    (goto-char (point-min))
    (let ((count 0))
      (while (re-search-forward "^\\* " nil t)
        (let* ((project-start (line-beginning-position))
               (project-end (save-excursion (org-end-of-subtree t) (point))))
          (goto-char project-start)
          (while (re-search-forward my/org-project-inbox-sections-regexp project-end t)
            (let* ((section-start (point))
                   (section-end
                    (save-excursion
                      (if (re-search-forward "^\\*\\{1,2\\} " project-end t)
                          (line-beginning-position)
                        project-end))))
              (goto-char section-start)
              (while (re-search-forward "^\\*\\*\\* \\(DONE\\|CANCELLED\\) " section-end t)
                (let* ((task-start (line-beginning-position))
                       (task-end (save-excursion (org-end-of-subtree t) (point)))
                       (task-text (buffer-substring-no-properties task-start task-end)))
                  (delete-region task-start task-end)
                  (save-excursion
                    (let ((done-pos (my/org--goto-project-done-section project-start project-end)))
                      (goto-char done-pos)
                      (insert "\n" task-text)
                      (setq count (1+ count))
                      (setq section-end (- section-end (length task-text)))))
                  (goto-char section-start)))))
          (goto-char project-end)))
      (message "Moved %d task%s to Done section" count (if (= count 1) "" "s")))))

(defun my/move-current-done-to-done-section ()
  "Move current DONE/CANCELLED task from Inbox/In Progress to Done."
  (interactive)
  (unless (derived-mode-p 'org-mode)
    (user-error "This command only works in org-mode"))
  (save-excursion
    (org-back-to-heading t)
    (let ((task-state (org-get-todo-state)))
      (unless (or (string= task-state "DONE") (string= task-state "CANCELLED"))
        (user-error "Current task is not DONE or CANCELLED"))
      (let* ((section-heading (save-excursion
                                (org-up-heading-safe)
                                (org-get-heading t t t t))))
        (unless (member section-heading my/org-project-inbox-sections)
          (user-error "Current task is not in Inbox or In Progress section"))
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
          (delete-region task-start task-end)
          (let ((done-pos (my/org--goto-project-done-section project-start project-end)))
            (goto-char done-pos)
            (insert "\n" task-text)
            (message "Moved task to Done section")))))))
