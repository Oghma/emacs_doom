;;; autoload/billing.el -*- lexical-binding: t; -*-

(defun my/org-time-to-hours (time-string)
  "Convert org time string like '2d 3:45' to decimal hours.
Supports formats: '2d 3:45', '3:45', and combinations.
Returns total hours as a float."
  (let ((days 0)
        (hours 0)
        (minutes 0))
    (when (string-match "\\([0-9]+\\)d" time-string)
      (setq days (string-to-number (match-string 1 time-string))))
    (when (string-match "\\([0-9]+\\):\\([0-9]+\\)" time-string)
      (setq hours (string-to-number (match-string 1 time-string))
            minutes (string-to-number (match-string 2 time-string))))
    (+ (* days 24.0) hours (/ minutes 60.0))))

(defun my/minutes-to-time-string (minutes)
  "Convert MINUTES to an org time string like '2d 3:45'."
  (let* ((total-mins (round minutes))
         (days (/ total-mins 1440))
         (remaining (% total-mins 1440))
         (hours (/ remaining 60))
         (mins (% remaining 60)))
    (if (> days 0)
        (format "%dd %d:%02d" days hours mins)
      (format "%d:%02d" hours mins))))

(defun my/minutes-to-hh:mm (minutes)
  "Convert MINUTES to an HH:MM string where 1 day = 24 hours."
  (let* ((total-mins (round minutes))
         (hours (/ total-mins 60))
         (mins (% total-mins 60)))
    (format "%d:%02d" hours mins)))

(defun my/collect-clock-entries-from-file (file tstart tend project-times)
  "Collect clock entries from FILE within [TSTART, TEND].
Updates PROJECT-TIMES hash table with minutes per ProjectID.
Returns total minutes collected from FILE."
  (let ((file-minutes 0))
    (when (and (file-exists-p file)
               (not (backup-file-name-p file))
               (string-match "\\.org$" file))
      (with-current-buffer (find-file-noselect file)
        (save-excursion
          (save-restriction
            (widen)
            (goto-char (point-min))
            (while (re-search-forward org-clock-line-re nil t)
              (let* ((element (org-element-at-point))
                     (timestamp (org-element-property :value element))
                     (duration (org-element-property :duration element)))
                (when (and timestamp duration)
                  (let* ((raw-ts (org-element-property :raw-value timestamp))
                         (clock-time (when raw-ts
                                      (org-time-string-to-seconds raw-ts))))
                    (when (and clock-time
                               (or (not tstart) (>= clock-time tstart))
                               (or (not tend) (<= clock-time tend)))
                      (let ((project-id (save-excursion
                                          (org-back-to-heading t)
                                          (org-entry-get nil "ProjectID" t))))
                        (when project-id
                          (let ((minutes (org-duration-to-minutes duration)))
                            (puthash project-id
                                     (+ (gethash project-id project-times 0)
                                        minutes)
                                     project-times)
                            (setq file-minutes (+ file-minutes minutes)))))))))))))
    file-minutes)))

(defun my/parse-time-range (params)
  "Parse time range from PARAMS.
Handles both :block (thismonth, lastmonth, etc.) and :tstart/:tend.
Returns cons cell (TSTART . TEND) in seconds since epoch."
  (let ((block (plist-get params :block))
        (tstart (plist-get params :tstart))
        (tend (plist-get params :tend)))
    (when block
      (let ((range (org-clock-special-range block nil t)))
        (setq tstart (car range)
              tend (nth 1 range))))
    (when (stringp tstart)
      (setq tstart (org-time-string-to-seconds tstart)))
    (when (stringp tend)
      (setq tend (org-time-string-to-seconds tend)))
    (cons tstart tend)))

(defun my/insert-billing-table (project-times total-minutes)
  "Insert billing summary table using PROJECT-TIMES and TOTAL-MINUTES."
  (insert "| ProjectID | Time | Hours (h:mm) |\n")
  (insert "|-----------|------|-------------|\n")
  (let ((projects (sort (hash-table-keys project-times) #'string<)))
    (dolist (project projects)
      (let* ((minutes (gethash project project-times))
             (time-str (my/minutes-to-time-string minutes))
             (hours-str (my/minutes-to-hh:mm minutes)))
        (insert (format "| %s | %s | %s |\n"
                        project time-str hours-str)))))
  (insert "|-----------|------|-------------|\n")
  (insert (format "| *TOTAL* | %s | %s |\n"
                  (my/minutes-to-time-string total-minutes)
                  (my/minutes-to-hh:mm total-minutes))))
;;;###autoload
(defun org-dblock-write:billing-summary (params)
  "Generate billing summary grouped by ProjectID.
PARAMS can include :block, :tstart, :tend, and :scope options.
Update with `org-ctrl-c-ctrl-c' on the BEGIN line."
  (require 'org-clock)
  (require 'org-element)
  (let* ((scope (or (plist-get params :scope)
                    (lambda ()
                      (directory-files-recursively org-directory "\\.org$"))))
         (files (if (functionp scope) (funcall scope) scope))
         (time-range (my/parse-time-range params))
         (tstart (car time-range))
         (tend (cdr time-range))
         (project-times (make-hash-table :test 'equal))
         (total-minutes 0))
    (dolist (file files)
      (setq total-minutes
            (+ total-minutes
               (my/collect-clock-entries-from-file
                file tstart tend project-times))))
    (my/insert-billing-table project-times total-minutes)))


(provide 'oghma-billing)
