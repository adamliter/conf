;;; $DOOMDIR/config.el -*- lexical-binding: t; -*-

;; Place your private configuration here! Remember, you do not need to run 'doom
;; sync' after modifying this file!


;; Some functionality uses this to identify you, e.g. GPG configuration, email
;; clients, file templates and snippets. It is optional.
;; (setq user-full-name "John Doe"
;;       user-mail-address "john@doe.com")
(setq user-full-name "Adam Liter"
      user-mail-address "io@adamliter.org"
      adamliter/my-gpg-key "375B63141683A4D4669E121798723A2089026CD6")

;; Doom exposes five (optional) variables for controlling fonts in Doom:
;;
;; - `doom-font' -- the primary font to use
;; - `doom-variable-pitch-font' -- a non-monospace font (where applicable)
;; - `doom-big-font' -- used for `doom-big-font-mode'; use this for
;;   presentations or streaming.
;; - `doom-symbol-font' -- for symbols
;; - `doom-serif-font' -- for the `fixed-pitch-serif' face
;;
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
(setq doom-font
      (font-spec :family "Monaspace Neon NF" :size 12 :weight 'regular))

;; There are two ways to load a theme. Both assume the theme is installed and
;; available. You can either set `doom-theme' or manually load a theme with the
;; `load-theme' function. This is the default:
(setq doom-theme 'doom-one-light)
;; Specify both a dark and light theme, like so and Doom will choose which one
;; to load based on your system light/dark setting:
;;
;;   (setq doom-theme '(doom-one   . doom-one-light))   ; (DARK . LIGHT)
;;
;; If you want more pro-active theme switching based on OS light/dark mode, look
;; up the `auto-dark' package.

;; This determines the style of line numbers in effect. If set to `nil', line
;; numbers are disabled. For relative line numbers, set this to `relative'.
(setq display-line-numbers-type 'relative)

;; If you use `org' and don't want your org files in the default location below,
;; change `org-directory'. It must be set before org loads!
(setq org-directory "~/org/"
      org-roam-directory org-directory
      org-roam-db-location (concat org-directory ".org-roam.db"))

(setq citar-bibliography (list (concat org-directory "references/main.bib"))
      citar-library-paths (list (concat org-directory "references/pdfs/"))
      citar-org-roam-subdir "references/notes/"
      citar-notes-paths (list (concat org-directory citar-org-roam-subdir)))

(with-eval-after-load 'org
  (setq org-startup-folded 'show3levels
        org-ellipsis " [...] "))

;; Whenever you reconfigure a package, make sure to wrap your config in an
;; `with-eval-after-load' block, otherwise Doom's defaults may override your
;; settings. E.g.
;;
;;   (with-eval-after-load 'PACKAGE
;;     (setq x y))
;;
;; The exceptions to this rule:
;;
;;   - Setting file/directory variables (like `org-directory')
;;   - Setting variables which explicitly tell you to set them before their
;;     package is loaded (see 'C-h v VARIABLE' to look them up).
;;   - Setting doom variables (which start with 'doom-' or '+').
;;
;; Here are some additional functions/macros that will help you configure Doom.
;;
;; - `load!' for loading external *.el files relative to this one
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

(setq +latex-viewers '(pdf-tools skim evince sumatrapdf zathura okular))
;; Repositories in ~/git are bare checkouts:
;;
;;   ~/git/<repo>/.bare/       the bare repository
;;   ~/git/<repo>/.git         a file, "gitdir: ./.bare"
;;   ~/git/<repo>/<branch>/    one worktree per branch
;;
;; Projectile searches a path to exactly the depth given, so depth 2 finds the
;; worktrees and depth 1 finds anything that is still a plain clone. The
;; container ~/git/<repo> has a .git file and would count as a project of its
;; own, so it is ignored, and so is anything inside .bare.
(defun adamliter/worktree-branch (root)
  "Return the branch checked out in the worktree at ROOT, or nil.
Reads the worktree's HEAD so that slashes in branch names are preserved."
  (let ((dotgit (expand-file-name ".git" root)))
    (when (file-regular-p dotgit)
      (with-temp-buffer
        (insert-file-contents dotgit)
        (when (looking-at "gitdir: \\(.+\\)")
          (let ((head (expand-file-name "HEAD"
                                        (expand-file-name (match-string 1)
                                                          root))))
            (when (file-readable-p head)
              (with-temp-buffer
                (insert-file-contents head)
                (when (looking-at "ref: refs/heads/\\(.+\\)")
                  (match-string 1))))))))))

(defun adamliter/projectile-project-name (root)
  "Name projects <repo>:<branch> for worktrees of bare checkouts.
Other projects use their directory name."
  (let* ((dir (directory-file-name root))
         (parent (file-name-directory dir))
         (name (file-name-nondirectory dir)))
    (if (file-directory-p (expand-file-name ".bare" parent))
        (let ((repo (file-name-nondirectory (directory-file-name parent)))
              (branch (adamliter/worktree-branch root)))
          (if branch
              (concat repo ":" branch)
            name))
      name)))

(defun adamliter/projectile-ignored-project-p (root)
  "Return non-nil for a bare checkout's container and for its .bare directory.
Also for what Doom ignores by itself (temporary files, its own packages)."
  (let ((root (file-name-as-directory (expand-file-name root))))
    (or (doom-project-ignored-p root)
        (string-match-p "/\\.bare/" root)
        (file-directory-p (expand-file-name ".bare" root)))))

(defun adamliter/projectile-refresh-known-projects (&rest _)
  "Bring the list of known projects in line with what is on disk.
Drop projects that are gone or ignored (a clone that became a bare
checkout leaves its container behind in the list), then look for new
ones in `projectile-project-search-path'.  Worktrees come and go from
the shell, so this runs before every project switch; it takes a few
hundredths of a second."
  (setq projectile-known-projects
        (seq-remove #'projectile-ignored-project-p projectile-known-projects))
  (projectile--cleanup-known-projects)
  (projectile-discover-projects-in-search-path))

(setq projectile-project-search-path '(("~/git/" . 1) ("~/git/" . 2) ("~/conf/" . 1))
      projectile-project-name-function #'adamliter/projectile-project-name
      projectile-ignored-project-function #'adamliter/projectile-ignored-project-p)

(with-eval-after-load 'projectile
  (advice-add 'projectile-switch-project :before
              #'adamliter/projectile-refresh-known-projects))

;; Doom names the workspace of a project after the project, but only when the
;; project is opened in the empty first workspace. For every later one its code
;; that keeps workspace names unique runs, and that names the workspace after
;; the last directory of the root, here the worktree (e.g., "main"). Give those
;; the project's name too, unless another workspace has it.
(defun adamliter/workspace-use-project-name (&rest _)
  "Rename the current workspace to the name of the project it was made for."
  (when (bound-and-true-p persp-mode)
    (let* ((current (+workspace-current-name))
           (root (persp-parameter '+workspace-project (+workspace-current)))
           (name (and root (doom-project-name root))))
      (when (and name
                 (not (equal name current))
                 (not (+workspace-exists-p name)))
        (+workspace-rename current name)))))

(advice-add '+workspaces-switch-to-project-h :after
            #'adamliter/workspace-use-project-name)
(setq auth-sources '("~/.authinfo.gpg"))
(setq doom-scratch-initial-major-mode 'org-mode)

(setq adamliter/my-gpg-key-sign-git-arg (format "--gpg-sign=%s" adamliter/my-gpg-key)
      transient-values
      `(
        (magit-commit ,adamliter/my-gpg-key-sign-git-arg)
        (magit-fetch "--prune")
        (magit-pull "--rebase" "--autostash")
        (magit-merge ,adamliter/my-gpg-key-sign-git-arg)
        (magit-rebase "--autostash" ,adamliter/my-gpg-key-sign-git-arg)
        (magit-revert "--edit" "--autostash" ,adamliter/my-gpg-key-sign-git-arg)
        (magit-cherry-apply ,adamliter/my-gpg-key-sign-git-arg)))

(with-eval-after-load 'emojify
  (setq emojify-inhibit-major-modes
        (append emojify-inhibit-major-modes '(rustic-mode vterm-mode magit-mode))))

;; Debugging Python with dape (SPC d d, then "debugpy" or "debugpy-module").
;; dape's own configurations run "python -m debugpy.adapter", which needs
;; debugpy in every project's environment and the right "python" on Emacs's
;; PATH.  Here the adapter is the one installed as a uv tool, and it is told
;; which Python runs the program: the project's .venv if there is one.
(defun adamliter/dape-python ()
  "Return the Python that runs the program being debugged."
  (let ((venv (expand-file-name ".venv/bin/python" (dape-cwd))))
    (if (file-executable-p venv)
        venv
      (or (executable-find "python3") "python3"))))

(with-eval-after-load 'dape
  (dolist (name '(debugpy debugpy-module))
    (let ((config (copy-tree (alist-get name dape-configs))))
      (setq config (plist-put config 'ensure 'dape-ensure-command))
      (setq config (plist-put config 'command "debugpy-adapter"))
      (setq config (plist-put config 'command-args
                              '("--host" "127.0.0.1" "--port" :autoport)))
      (setq config (plist-put config :python 'adamliter/dape-python))
      (setf (alist-get name dape-configs) config))))

;; The mouse in terminal frames (ec): clicking moves point and picks windows,
;; and the wheel scrolls.  Doom's tty module leaves this to Emacs from version
;; 31 on, and Emacs does not turn it on with TERM=xterm-emacs.
(add-hook 'tty-setup-hook #'xterm-mouse-mode)

(with-eval-after-load 'magit
  ;; Git hooks (prek) run under Magit's pty, so they print color escapes.
  ;; Render them once the process finishes.
  (setq magit-process-apply-ansi-colors t)
  (magit-delta-mode +1)
  (magit-todos-mode +1))
(with-eval-after-load 'magit-delta
  (add-to-list 'magit-delta-delta-args "magit-delta")
  (add-to-list 'magit-delta-delta-args "--features"))

(setq
 fancy-splash-image (file-name-concat doom-user-dir "assets/doom-emacs-dark.svg")
 +doom-dashboard-functions '(doom-dashboard-widget-banner))

(map!
 :after casual-dired
 :map dired-mode-map
 :desc "Toggle dired transient menu from casual-dired package."
 "C-'" #'casual-dired-tmenu)

(setq ispell-program-name "aspell")

(with-eval-after-load 'recentf
  (add-to-list 'recentf-exclude "/private/var/folders/.*pass"))

(with-eval-after-load 'python
  (set-formatter! 'ruff :modes '(python-mode python-ts-mode)))
;; Doom formats with the language server when `+format-with' is nil, and `ty'
;; cannot format, so saving would do nothing. (`setq-hook!' takes hook names,
;; not mode names.)
(setq-hook! '(python-mode-hook python-ts-mode-hook) +format-with 'ruff)

;; Doom formats with the language server when there is one, and otherwise with
;; the formatter that Apheleia maps to the major mode. Prefer these instead.
;; Dockerfiles: Doom's docker module already maps them to dockerfmt; this makes
;; it win over the language server too.
(setq-hook! '(dockerfile-mode-hook dockerfile-ts-mode-hook) +format-with 'dockerfmt)

;; TOML: Apheleia's formatter is taplo, which is not installed, and running it
;; would reformat other people's pyproject.toml files anyway.
(setq +format-on-save-disabled-modes
      (append '(toml-ts-mode conf-toml-mode)
              +format-on-save-disabled-modes))

;; Use only `ty' as the Python language server. lsp-mode also knows `ruff' (an
;; add-on server that runs next to the primary one), `pylsp' and `pyls'.
;; Formatting still uses the `ruff format' CLI through the formatter above.
;;
;; Use only `tsgo' for TypeScript and JavaScript: the language server built
;; into typescript 7 (`tsc --lsp --stdio'). lsp-mode expects a `tsgo' command
;; from the preview package, so point it at `tsc'. `ts-ls' runs
;; typescript-language-server, which needs the tsserver.js that typescript 7
;; no longer ships, and it has the higher priority, so disable it.
(setq lsp-clients-tsgo-path "tsc")
(with-eval-after-load 'lsp-mode
  (setq lsp-disabled-clients '(ruff pylsp pyls ts-ls)))

(add-to-list 'auto-mode-alist '("\\.typ\\'" . typst-ts-mode))
(with-eval-after-load 'lsp-mode
  (add-to-list 'lsp-language-id-configuration '(typst-ts-mode . "typst"))
  (lsp-register-client
   (make-lsp-client
    :new-connection (lsp-stdio-connection "tinymist")
    :activation-fn (lsp-activate-on "typst")
    :server-id 'typst-lsp))
  (add-hook 'typst-ts-mode-hook 'lsp-deferred)
  )

(with-eval-after-load 'evil-mode
  (evil-define-key 'insert agent-shell-mode-map (kbd "RET") #'newline)
  (evil-define-key 'normal agent-shell-mode-map (kbd "RET") #'comint-send-input))
(add-hook 'diff-mode-hook
          (lambda ()
            (when (string-match-p "\\*agent-shell-diff\\*" (buffer-name))
              (evil-emacs-state))))
(setq agent-shell-prefer-viewport-interaction t)

(require 'just-ts-mode)
(unless (treesit-ready-p 'just t)
  (just-ts-mode-install-grammar))

;; Tree-sitter grammars for the modules in init.el. Doom registers a pinned
;; recipe for each of them (`treesit-language-source-alist'), and installs a
;; missing grammar only after asking (`treesit-auto-install-grammar' is `ask').
;; This installs all of the missing ones at once, without asking. It needs a C
;; compiler (the Xcode command line tools). scripts/treesit-grammars runs it
;; from the bootstrap, in an Emacs daemon; run it by hand after Doom updates its
;; recipes. The list is in the file `treesit-grammars' next to this one, one
;; grammar per line, because that script reads it too.
(defvar adamliter/treesit-grammars
  (with-temp-buffer
    (insert-file-contents (expand-file-name "treesit-grammars" doom-user-dir))
    (mapcar #'intern (split-string (buffer-string) "[ \t\n]+" t)))
  "Grammars that `adamliter/treesit-install-grammars' installs.")

(defun adamliter/treesit-install-grammars ()
  "Install every missing grammar in `adamliter/treesit-grammars', without asking.
Return the list of grammars that are still missing."
  (interactive)
  (require 'treesit)
  ;; The grammars are public repositories. Ignore ~/.gitconfig, which rewrites
  ;; GitHub URLs to SSH, so that no SSH key or agent prompt is involved.
  (let ((process-environment (cons "GIT_CONFIG_GLOBAL=/dev/null" process-environment))
        installed failed)
    (dolist (lang adamliter/treesit-grammars)
      (unless (treesit-language-available-p lang)
        (if (not (alist-get lang treesit-language-source-alist))
            (push lang failed)
          ;; `treesit-install-language-grammar' reports a failed build as a
          ;; warning and returns normally, so check that the grammar loads.
          (condition-case err
              (treesit-install-language-grammar lang)
            (error (message "Installing the %s grammar failed: %s"
                            lang (error-message-string err))))
          (if (treesit-language-available-p lang)
              (push lang installed)
            (push lang failed)))))
    (message "Tree-sitter grammars installed: %s; failed or without a recipe: %s"
             (or (reverse installed) "none") (or (reverse failed) "none"))
    (nreverse failed)))

;; The ess module installs poly-markdown (for R Markdown), and that package
;; registers itself for every .md file. Its host mode is the regex-based
;; `markdown-mode', so plain Markdown files never reached `markdown-ts-mode',
;; and large ones were slow. Remove that entry, now and again when the package
;; loads (it adds the entry a second time then). R Markdown files have their
;; own entry (`poly-markdown+r-mode') and are not affected.
(defun adamliter/markdown-without-polymode ()
  "Remove `poly-markdown-mode' from `auto-mode-alist'."
  (setq auto-mode-alist (rassq-delete-all 'poly-markdown-mode auto-mode-alist)))
(adamliter/markdown-without-polymode)
(with-eval-after-load 'poly-markdown
  (adamliter/markdown-without-polymode))
