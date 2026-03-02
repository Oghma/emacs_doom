;;; +org.el -*- lexical-binding: t; -*-

;; Compatibility loader: org config now lives in focused +org-* modules.
(load! "+org-core")
(load! "+org-projects")
(load! "+org-capture")
(load! "+org-agenda")
