;;; +org-projects.el -*- lexical-binding: t; -*-

(defconst my/org-todo-source-sections '("Inbox" "Starting")
  "Sections whose done tasks are moved into the Completed section.")

(defconst my/org-state-section-alist
  '(("TODO"      . "Inbox")
    ("NEXT"      . "Inbox")
    ("WAITING"   . "Inbox")
    ("BLOCKED"   . "Inbox")
    ("STRT"      . "Starting")
    ("DONE"      . "Completed")
    ("CANCELLED" . "Completed"))
  "Alist mapping TODO states to their target section in todo.org.")

(defvar my/selected-project-id nil
  "ProjectID selected during org-capture, used by template expansion.")

(defun my/get-project-alist (file)
  "Read FILE (relative to `org-directory') and return alist of (DISPLAY . PROJECTID).
DISPLAY is \"Heading [tag1,tag2]\" for tagged entries, or just \"Heading\"."
  (let ((alist '())
        (file-path (expand-file-name file org-directory)))
    (when (file-exists-p file-path)
      (with-current-buffer (find-file-noselect file-path)
        (org-map-entries
         (lambda ()
           (when (= (org-current-level) 1)
             (let ((id (org-entry-get nil "ProjectID"))
                   (heading (org-get-heading t t t t))
                   (tags (org-get-tags)))
               (when id
                 (let ((display (if tags
                                    (format "%s [%s]" heading (string-join tags ","))
                                  heading)))
                   (push (cons display id) alist))))))
         nil 'file)))
    (nreverse alist)))

(defun my/prompt-project-name-and-id (file)
  "Show project names from FILE with `completing-read', store selection.
Sets `my/selected-project-id' and returns the ProjectID string."
  (let* ((alist (my/get-project-alist file))
         (name (completing-read "Select project: " alist nil t))
         (id (cdr (assoc name alist))))
    (setq my/selected-project-id id)
    id))

(defun my/prompt-work-project-id ()
  "Prompt for a work project and return its ProjectID."
  (my/prompt-project-name-and-id "projects.org"))

(defun my/prompt-personal-project-id ()
  "Prompt for a personal project and return its ProjectID."
  (my/prompt-project-name-and-id "personal.org"))

(defun my/prompt-project-id ()
  "Prompt for a project from both work and personal files.
Returns the ProjectID string."
  (let* ((work-alist (my/get-project-alist "projects.org"))
         (personal-alist (my/get-project-alist "personal.org"))
         (all-alist (append work-alist personal-alist)))
    (unless all-alist
      (user-error "No projects with ProjectID found in projects.org or personal.org"))
    (let* ((name (completing-read "Select project: " all-alist nil t))
           (id (cdr (assoc name all-alist))))
      (or id ""))))

(defun my/goto-todo-section (section)
  "Navigate to top-level SECTION in todo.org, creating it if needed.
Returns a marker suitable for org-capture."
  (let* ((file-path (expand-file-name "todo.org" org-directory))
         (buf (find-file-noselect file-path)))
    (with-current-buffer buf
      (widen)
      (goto-char (point-min))
      (if (re-search-forward
           (concat "^\\* " (regexp-quote section) "\\s-*$") nil t)
          (progn (end-of-line) (point-marker))
        (goto-char (point-max))
        (unless (bolp) (insert "\n"))
        (insert "* " section "\n")
        (forward-line -1)
        (end-of-line)
        (point-marker)))))

(defun my/goto-work-todo-section (section)
  "Prompt for a work project, then navigate to SECTION in todo.org."
  (my/prompt-work-project-id)
  (my/goto-todo-section section))

(defun my/goto-personal-todo-section (section)
  "Prompt for a personal project, then navigate to SECTION in todo.org."
  (my/prompt-personal-project-id)
  (my/goto-todo-section section))

(defun my/move-done-to-done-section ()
  "Move DONE/CANCELLED tasks from Inbox/Starting to Completed in current buffer."
  (interactive)
  (unless (derived-mode-p 'org-mode)
    (user-error "This command only works in org-mode"))
  (save-excursion
    (widen)
    (let (task-texts delete-regions)
      ;; Phase 1: collect tasks and their regions
      (dolist (section my/org-todo-source-sections)
        (goto-char (point-min))
        (when (re-search-forward
               (concat "^\\* " (regexp-quote section) "\\s-*$") nil t)
          (let ((section-end (save-excursion (org-end-of-subtree t) (point))))
            (while (re-search-forward
                    "^\\*\\* \\(DONE\\|CANCELLED\\) " section-end t)
              (let* ((beg (line-beginning-position))
                     (end (save-excursion (org-end-of-subtree t) (point))))
                (push (buffer-substring beg end) task-texts)
                (push (cons beg end) delete-regions))))))
      (if (null delete-regions)
          (message "No DONE/CANCELLED tasks to move")
        ;; Phase 2: delete from bottom to top to preserve positions
        (dolist (r (sort delete-regions (lambda (a b) (> (car a) (car b)))))
          (goto-char (car r))
          (delete-region (car r) (cdr r))
          (when (looking-at "\n") (delete-char 1)))
        ;; Phase 3: insert into Completed section
        (goto-char (point-min))
        (unless (re-search-forward "^\\* Completed\\s-*$" nil t)
          (goto-char (point-max))
          (unless (bolp) (insert "\n"))
          (insert "* Completed\n"))
        (end-of-line)
        (dolist (text (nreverse task-texts))
          (insert "\n" text))
        (message "Moved %d task%s to Completed"
                 (length task-texts)
                 (if (= (length task-texts) 1) "" "s"))))))

(defun my/move-current-done-to-done-section ()
  "Move the current DONE/CANCELLED task to the Completed section."
  (interactive)
  (unless (derived-mode-p 'org-mode)
    (user-error "This command only works in org-mode"))
  (save-excursion
    (org-back-to-heading t)
    (unless (member (org-get-todo-state) '("DONE" "CANCELLED"))
      (user-error "Current task is not DONE or CANCELLED"))
    (let ((parent (save-excursion
                    (org-up-heading-safe)
                    (org-get-heading t t t t))))
      (unless (member parent my/org-todo-source-sections)
        (user-error "Current task is not in %s"
                    (string-join my/org-todo-source-sections " or "))))
    (org-back-to-heading t)
    (let* ((beg (point))
           (end (save-excursion (org-end-of-subtree t) (point)))
           (text (buffer-substring beg end)))
      (delete-region beg end)
      (when (looking-at "\n") (delete-char 1))
      ;; Insert into Completed
      (goto-char (point-min))
      (unless (re-search-forward "^\\* Completed\\s-*$" nil t)
        (goto-char (point-max))
        (unless (bolp) (insert "\n"))
        (insert "* Completed\n"))
      (end-of-line)
      (insert "\n" text)
      (message "Moved task to Completed"))))

(defun my/auto-move-task-on-state-change ()
  "Move current task to the correct section when its TODO state changes.
Only acts on level-2 headings in `todo.org' inside `org-directory'."
  (when (and (buffer-file-name)
             (string= (file-truename (buffer-file-name))
                      (file-truename (expand-file-name "todo.org" org-directory)))
             (= (org-current-level) 2)
             org-state)
    (let* ((target-section (cdr (assoc org-state my/org-state-section-alist)))
           (current-section (save-excursion
                              (org-up-heading-safe)
                              (org-get-heading t t t t))))
      (when (and target-section
                 (not (string= target-section current-section)))
        (org-back-to-heading t)
        (let* ((beg (point))
               (end (save-excursion (org-end-of-subtree t) (point)))
               (text (buffer-substring beg end)))
          (delete-region beg end)
          (when (and (not (eobp)) (looking-at "\n"))
            (delete-char 1))
          ;; Find or create target section
          (goto-char (point-min))
          (if (re-search-forward
               (concat "^\\* " (regexp-quote target-section) "\\s-*$") nil t)
              (progn
                (org-end-of-subtree t)
                (skip-chars-backward "\n\t ")
                (end-of-line))
            (goto-char (point-max))
            (unless (bolp) (insert "\n"))
            (insert "* " target-section))
          ;; Insert task and position cursor on it
          (let ((task-start (1+ (point))))
            (insert "\n" text)
            (goto-char task-start))
          (message "Moved task to %s" target-section))))))

(add-hook 'org-after-todo-state-change-hook #'my/auto-move-task-on-state-change)

;; Reset state after capture completes (belt-and-suspenders: both hooks)
(add-hook 'org-capture-after-finalize-hook
          (lambda () (setq my/selected-project-id nil)))
(add-hook 'org-capture-prepare-finalize-hook
          (lambda () (setq my/selected-project-id nil)))
