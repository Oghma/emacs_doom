;;; +org-core.el -*- lexical-binding: t; -*-

(load! "autoload/billing")

(after! org
  (setq org-directory "~/Documents/Org/Agenda/")
  (unless (file-directory-p org-directory)
    (make-directory org-directory t))

  (setq org-agenda-files (list org-directory))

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

  (setq org-refile-targets '((org-agenda-files :maxlevel . 3))
        org-refile-use-outline-path 'file
        org-outline-path-complete-in-steps nil
        org-refile-allow-creating-parent-nodes 'confirm)

  (setq org-archive-location "%s_archive::")

  (setq org-clock-persist t
        org-clock-in-resume t
        org-clock-persist-query-resume nil
        org-clock-out-remove-zero-time-clocks t
        org-clock-report-include-clocking-task t)
  (org-clock-persistence-insinuate))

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
        (holiday-easter-etc -52 "Giovedi grasso")
        (holiday-easter-etc -47 "Martedi grasso")
        (holiday-easter-etc  -2 "Venerdi Santo")
        (holiday-easter-etc   0 "Pasqua")
        (holiday-easter-etc  +1 "Lunedi Pasqua")
        (holiday-fixed 8 15 "Assunzione di Maria")
        (holiday-fixed 11 1 "Ognissanti")))

(setq holiday-bahai-holidays nil
      holiday-hebrew-holidays nil
      holiday-islamic-holidays nil
      holiday-oriental-holidays nil)

(setq calendar-date-style 'european)

(after! org-modern
  (setq org-modern-star ["•" "◦" "▪" "▫" "▸" "▹" "▾" "▿"]
        org-modern-todo nil
        org-modern-tag nil
        org-modern-priority nil
        org-modern-checkbox nil))

(use-package! ultra-scroll
  :init
  (setq scroll-conservatively 3
        scroll-margin 0)
  :config
  (ultra-scroll-mode 1))

(after! smartparens
  (defun sp-lisp-in-lisp-src-block-p (_id _action _context)
    "Return non-nil when point is in a Lisp Org src block.
This override prevents Smartparens from invoking Org parser APIs in
non-Org buffers."
    (and (derived-mode-p 'org-mode)
         (org-in-src-block-p)
         (let* ((element (org-element-at-point))
                (lang (org-element-property :language element))
                (mode (intern (concat
                               (if (string= lang "elisp") "emacs-lisp" lang)
                               "-mode"))))
           (memq mode sp-lisp-modes)))))
