;;; $DOOMDIR/config.el -*- lexical-binding: t; -*-

;; Place your private configuration here! Remember, you do not need to run 'doom
;; sync' after modifying this file!


;; Some functionality uses this to identify you, e.g. GPG configuration, email
;; clients, file templates and snippets. It is optional.
;; (setq user-full-name "John Doe"
;;       user-mail-address "john@doe.com")

;; Doom exposes five (optional) variables for controlling fonts in Doom:
;;
;; - `doom-font' -- the primary font to use
;; - `doom-variable-pitch-font' -- a non-monospace font (where applicable)
;; - `doom-big-font' -- used for `doom-big-font-mode'; use this for
;;   presentations or streaming.
;; - `doom-symbol-font' -- for symbols
;; - `doom-serif-font' -- for the `fixed-pitch-serif' face
;;
(setq doom-font (font-spec :family "JetBrainsMono NF" :size 26)
      doom-variable-pitch-font (font-spec :family "Monospace" :size 20))



;; See 'C-h v doom-font' for documentation and more examples of what they
;; accept. For example:
;;
;;(setq doom-font (font-spec :family "Fira Code" :size 12 :weight 'semi-light)
;;      doom-variable-pitch-font (font-spec :family "Fira Sans" :size 13))
;;
;; If you or Emacs can't find your font, use 'M-x describe-font' to look them
;; up, `M-x eval-region' to execute elisp code, and 'M-x doom/reload-font' to
;; refresh your font settings. If Emacs still can't find your font, it likely
;; wasn't installed correctly. Font issues are rarely Doom issues!

;; There are two ways to load a theme. Both assume the theme is installed and
;; available. You can either set `doom-theme' or manually load a theme with the
;; `load-theme' function. This is the default:
(setq doom-theme 'doom-one)

;; This determines the style of line numbers in effect. If set to `nil', line
;; numbers are disabled. For relative line numbers, set this to `relative'.
(setq display-line-numbers-type t)

;; If you use `org' and don't want your org files in the default location below,
;; change `org-directory'. It must be set before org loads!
(setq org-directory "~/org/")


;; Whenever you reconfigure a package, make sure to wrap your config in an
;; `after!' block, otherwise Doom's defaults may override your settings. E.g.
;;
;;   (after! PACKAGE
;;     (setq x y))
;;
;; The exceptions to this rule:
;;
;;   - Setting file/directory variables (like `org-directory')
;;   - Setting variables which explicitly tell you to set them before their
;;     package is loaded (see 'C-h v VARIABLE' to look up their documentation).
;;   - Setting doom variables (which start with 'doom-' or '+').
;;
;; Here are some additional functions/macros that will help you configure Doom.
;;
;; - `load!' for loading external *.el files relative to this one
;; - `use-package!' for configuring packages
;; - `after!' for running code after a package has loaded
;; - `add-load-path!' for adding directories to the `load-path', relative to
;;   this file. Emacs searches the `load-path' when you load packages with
;;   `require' or `use-package'.
;; - `map!' for binding new keys
;;
;; To get information about any of these functions/macros, move the cursor over
;; the highlighted symbol at press 'K' (non-evil users must press 'C-c c k').
;; This will open documentation for it, including demos of how they are used.
;; Alternatively, use `C-h o' to look up a symbol (functions, variables, faces,
;; etc).
;;
;; You can also try 'gd' (or 'C-c c d') to jump to their definition and see how
;; they are implemented.

;; ================================
;; Org Agenda Setup (LeetCode OS)
;; ================================

(setq org-agenda-files
      '("~/dev/leetcode/project/leetcode/org"))

;; Open agenda quickly
(global-set-key (kbd "C-c a") #'org-agenda)

(defun my/duplicate-current-line-below ()
  "Duplicate the current line and move point to the duplicate."
  (interactive)
  (let ((column (current-column)))
    (duplicate-line)
    (forward-line 1)
    (move-to-column column)))

(map! :leader
      :desc "Duplicate current line"
      "d" #'my/duplicate-current-line-below)

(defun my/replace-regexp-in-buffer-last-word (word replacement)
  "Replace the last whole-word occurrence of WORD on each line."
  (interactive (list (read-string "Word to find: ")
                    (read-string "Replace with: ")))
  (when (string= word "")
    (user-error "Word to find cannot be empty"))
  (let ((regexp (concat "\\(.*\\)\\b" (regexp-quote word) "\\b"))
        (count 0))
    (save-excursion
      (goto-char (point-min))
      (while (re-search-forward regexp nil t)
        (replace-match (concat (match-string 1) replacement) t t)
        (setq count (1+ count))))
    (message "Replaced %d occurrence(s)" count)))

;; C++ tree-sitter buffers use clangd's clang-tidy checks and clang-format.
(after! lsp-clangd
  (add-to-list 'lsp-clients-clangd-args "--clang-tidy"))

(after! apheleia
  (add-to-list 'apheleia-mode-alist '(c++-ts-mode . clang-format)))

;; Log DONE timestamps automatically
(setq org-log-done 'time)

;; ================================
;; Org Mode
;; ================================

(after! org
  ;; Better visual appearance
  (setq org-hide-leading-stars t
        org-startup-indented t)

  ;; Agenda
  (setq org-agenda-span 7

        ;; Your LeetCode Org files
        org-agenda-files
        '("~/dev/leetcode/project/leetcode/org"))

  ;; Record when tasks are completed
  (setq org-log-done 'time))

;; Convenient shortcut
(map! :leader
      :desc "Org Agenda"
      "o a" #'org-agenda)

(global-set-key (kbd "C-c a") #'org-agenda)

