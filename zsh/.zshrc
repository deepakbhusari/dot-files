# =========================================================
# 0. Q PRE BLOCK (KEEP TOP)
# =========================================================
[[ -f "${HOME}/Library/Application Support/amazon-q/shell/zshrc.pre.zsh" ]] &&
  builtin source "${HOME}/Library/Application Support/amazon-q/shell/zshrc.pre.zsh"

# =========================================================
# 1. CORE ENV
# =========================================================
export EDITOR=vi
export TERM=xterm-256color
export HISTFILE="$HOME/.zsh_history"
export HISTSIZE=10000
export SAVEHIST=10000


setopt HIST_IGNORE_DUPS HIST_IGNORE_SPACE
unsetopt XTRACE
bindkey -v

# =========================================================
# 2. PATH (FAST SINGLE PASS)
# =========================================================
typeset -U path PATH
path=(
  $HOME/.config/emacs/bin
  /opt/homebrew/opt/llvm/bin
  /opt/homebrew/bin
  /usr/local/bin
  $HOME/.bun/bin
  $HOME/.local/bin
  $HOME/.console-ninja/.bin
  $path
)
export PATH

# =========================================================
# 3. BASIC ALIASES
# =========================================================
alias brew='arch -arm64 brew'

alias clr='clear'
alias cwd='printf "%s" "$PWD" | pbcopy'


alias dus="du -hs . 2>/dev/null"
alias d="du -khd 1"
alias dust="dust -T 8 -B"

e() {
  if ! command -v yabai >/dev/null 2>&1; then
    print -u2 "e: yabai is required to focus and fullscreen the Emacs window."
    return 127
  fi

  if ! command -v python3 >/dev/null 2>&1; then
    print -u2 "e: python3 is required to identify the Emacs window."
    return 127
  fi

  local existing_emacs_ids
  existing_emacs_ids=$(yabai -m query --windows 2>/dev/null |
    python3 -c 'import json, sys; print(",".join(str(w["id"]) for w in json.load(sys.stdin) if w.get("app") == "Emacs"))' 2>/dev/null) || {
    print -u2 "e: could not query Yabai windows."
    return 1
  }

  arch -arm64 ~/.config/emacs/bin/doom emacs "$@" &
  local emacs_pid=$!
  local attempt
  local emacs_window_id
  local fullscreen_state

  for attempt in {1..100}; do
    emacs_window_id=$(yabai -m query --windows 2>/dev/null |
      python3 -c 'import json, sys; windows = json.load(sys.stdin); old = set(filter(None, sys.argv[1].split(","))); matches = [w["id"] for w in windows if w.get("app") == "Emacs"]; fresh = [wid for wid in matches if str(wid) not in old]; selected = fresh or matches; print(max(selected) if selected else "")' "$existing_emacs_ids" 2>/dev/null)
    if [[ -n "$emacs_window_id" ]]; then
      if ! yabai -m window --focus "$emacs_window_id"; then
        wait "$emacs_pid"
        return 1
      fi

      fullscreen_state=$(yabai -m query --windows --window "$emacs_window_id" 2>/dev/null |
        python3 -c 'import json, sys; print(json.load(sys.stdin).get("has-fullscreen-zoom", False))' 2>/dev/null)
      if [[ "$fullscreen_state" != "True" ]]; then
        yabai -m window "$emacs_window_id" --toggle zoom-fullscreen || {
          wait "$emacs_pid"
          return 1
        }
      fi

      for attempt in {1..20}; do
        fullscreen_state=$(yabai -m query --windows --window "$emacs_window_id" 2>/dev/null |
          python3 -c 'import json, sys; print(json.load(sys.stdin).get("has-fullscreen-zoom", False))' 2>/dev/null)
        [[ "$fullscreen_state" == "True" ]] && break
        sleep 0.1
      done
      if [[ "$fullscreen_state" != "True" ]]; then
        print -u2 "e: Yabai did not confirm fullscreen for the Emacs window."
        wait "$emacs_pid"
        return 1
      fi

      if ! yabai -m window --focus "$emacs_window_id"; then
        wait "$emacs_pid"
        return 1
      fi

      wait "$emacs_pid"
      return $?
    fi
    sleep 0.1
  done

  print -u2 "e: timed out waiting for the Emacs window; leaving it open."
  wait "$emacs_pid"
}

alias fdd='fd -t d | fzf|pbcopy'
alias fdf='fd -t f | fzf|pbcopy'
alias fdh='fd -HI .| fzf|pbcopy'
#multiple files
alias fdm='fd .|fzf -m|pbcopy'
alias fdg='rg . -l|fzf --preview "cat {}"'

f() {
  local selected
  selected=$(fd -HI . | fzf) || return
  printf '%s' "$selected" | pbcopy
}

alias ff='fzf'
alias ffa='fzf --hidden --no-ignore'
alias fkill='ps -ef | fzf | awk "{print \$2}" | xargs -r kill'
alias fgit='git log --oneline --all | fzf'

alias g="rg --colors 'match:fg:magenta' 2>/dev/null"
alias gwl="git worktree list"

alias hx="hexdump -C"
alias h="cd ~"
alias hs="history 1000|rg"

alias i="iostat -Iw 5 disk0"

alias ls="lsd -a"
alias ll="lsd --long --sort time --reverse"
alias la="lsd -a --long --sort time --reverse"

alias pk="pkg-config --libs --cflags"
alias py="python3"
alias pyserver="python3 -m http.server 7777"

# git
alias gb="git branch"
alias gbr="git branch --remote"
alias gds="git diff --staged"
alias gput="git push --tags"
alias gsp="git status --porcelain"
alias gss="git status --short"
alias gtl="git tag -l"
alias gcm="git commit -v -m"
alias gp="git pull --rebase"
alias gu="git push"
alias gd="git diff"
alias gdw="git diff -w"
alias gl="git log --stat"
#alias glo="git log --oneline --graph --decorate --all"
alias glo="git log --color --graph --pretty=format:'%C(#dc322f)%h%C(#b58900)%d %C(#eee8d5)%s %C(#dc322f)| %C(#586f75)%cr %C(#dc322f)| %C(#586e75)%an%Creset' --abbrev-commit"
alias gls="glo --stat"
alias gs="git status"
alias gsw="git switch "
alias gsc="git switch -c"

#process
alias pg="pgrep"

alias x="exit"

bl() { if [[ -n "$1" ]]; then
        brew list|rg $1
       else 
         brew list
       fi
     }
p() {ps aux|rg $1|rg -v "rg"}

# =========================================================
# 4. FUNCTIONS
# =========================================================

# Apply a colored Finder tag: ftag [0-7] file1 [file2] ...
ftag() {
  if [[ $# -eq 0 ]]; then
    print "Usage: ftag [0-7] file1 [file2] ..."
    print "Adds or updates a color-named Finder tag:"
    print "  0 No color  1 Orange  2 Red  3 Yellow"
    print "  4 Blue      5 Purple  6 Green 7 Gray"
    print "Use: ftag -s file1 [file2] ... to show current color."
    return 0
  fi

  local -a python_args
  if [[ "$1" == "-s" ]]; then
    if [[ $# -lt 2 ]]; then
      print -u2 "Usage: ftag -s file1 [file2] ..."
      return 2
    fi
    python_args=(--show "${@:2}")
  elif [[ $# -lt 2 || "$1" != <0-7> ]]; then
    print -u2 "Usage: ftag [0-7] file1 [file2] ..."
    print -u2 "Color must be a number from 0 to 7, followed by at least one path."
    return 2
  else
    python_args=(--set "$@")
  fi

  if ! command -v python3 >/dev/null 2>&1; then
    print -u2 "ftag: python3 is required."
    return 127
  fi

  if ! command -v xattr >/dev/null 2>&1; then
    print -u2 "ftag: xattr is required."
    return 127
  fi

  python3 - "${python_args[@]}" <<'PYTHON'
import plistlib
import subprocess
import sys

mode = sys.argv[1]
color_names = {
    "No color", "Orange", "Red", "Yellow", "Blue", "Purple", "Green", "Gray"
}
attribute = "com.apple.metadata:_kMDItemUserTags"

if mode == "--set":
    color_index = int(sys.argv[2])
    color = [
        None,
        ("Orange", 7),
        ("Red", 6),
        ("Yellow", 5),
        ("Blue", 4),
        ("Purple", 3),
        ("Green", 2),
        ("Gray", 1),
    ][color_index]
    tag = f"{color[0]}\n{color[1]}" if color else None
    paths = sys.argv[3:]
else:
    color_names_by_index = {
        1: "Gray",
        2: "Green",
        3: "Purple",
        4: "Blue",
        5: "Yellow",
        6: "Red",
        7: "Orange",
    }
    paths = sys.argv[2:]

for path in paths:
    try:
        attrs = subprocess.run(["xattr", path], capture_output=True, text=True)
        if attrs.returncode:
            raise OSError(attrs.stderr.strip() or f"could not read attributes for {path}")
        tags = []
        if attribute in attrs.stdout.splitlines():
            raw_tags = subprocess.run(
                ["xattr", "-px", attribute, path], capture_output=True, text=True
            )
            if raw_tags.returncode:
                raise OSError(raw_tags.stderr.strip() or f"could not read tags for {path}")
            tags = plistlib.loads(bytes.fromhex(raw_tags.stdout))
        if not isinstance(tags, list) or not all(isinstance(item, str) for item in tags):
            raise ValueError("Finder tag metadata is not a string list")

        if mode == "--show":
            colors = []
            for item in tags:
                parts = item.split("\n", 1)
                if len(parts) == 2 and parts[1].isdigit():
                    color_name = color_names_by_index.get(int(parts[1]))
                    if color_name and color_name not in colors:
                        colors.append(color_name)
            print(f"{path}: {', '.join(colors) if colors else 'No color'}")
        else:
            tags = [item for item in tags if item.split("\n", 1)[0] not in color_names]
            if tag is not None:
                tags.append(tag)
            value = plistlib.dumps(tags, fmt=plistlib.FMT_BINARY).hex()
            result = subprocess.run(
                ["xattr", "-wx", attribute, value, path], capture_output=True, text=True
            )
            if result.returncode:
                raise OSError(result.stderr.strip() or f"could not set tag on {path}")
    except (OSError, ValueError, plistlib.InvalidFileException) as error:
        print(f"ftag: {path}: {error}", file=sys.stderr)
        sys.exit(1)
PYTHON
}

#fold files with specific width
fld() { fold -s -w "$1" "$2" > "$3" }

#directory size
dir_size() { du -hsx "$1" }

#find files with size that is passed to function
f1() { find . -type f -size +"$1" -exec ls -sh {} \; 2>/dev/null }

#find directories by name and show their sizes
fdn() {
  if [[ $# -ne 2 ]]; then
    echo "Usage: fdn <path> <directory-name>"
    return 2
  fi

  #linux
  #find "$1" -type d -name "$2" -prune -exec du -sh {} + 2>/dev/null | sort -rh
  #mac
  fd --type d --glob --case-sensitive --unrestricted "zsh" "." \
 +       --exec-batch du -sh 2>/dev/null | sort -rh

}

#git clone function to shallow clone with depth=1 
gcd() {
  if [[ -n "$1" ]]; then
    git clone --depth "$1" "${@:2}"
  else
    git clone "$@"
  fi
}

#c compiler
c() { clang -std=c2x -Wall -Wextra -pedantic "$@" }

sd() { sed "s/\(.*\) \(.*\)/\1$1 \2/" "$2" }

sdb() { sed "s/\(num\)\(.*r\)/\1->\2/" "$2" }

#function to copy file contents to clipboard
clip() { cat "$1" | pbcopy }

#function to show git commit message prefix
showgit_message_prefix () {
echo "build:
chore:
ci:
docs:
feat:
fix:
perf:
refactor:
revert:
style:
test:"
}

#function to switch develop (rebase) and then create new branch
branch() {
  # Get current branch name
  current=$(git rev-parse --abbrev-ref HEAD 2>/dev/null) || {
    echo "Not in a git repository."
    return 1
  }

  if git show-ref --verify --quiet refs/heads/develop; then
    git switch develop || return 1
  else
    git switch main || return 1
  fi

  git pull --rebase || return 1

  # Extract prefix and number
  if [[ $current =~ ^([a-zA-Z0-9_-]+)-([0-9]+)$ ]]; then
    prefix=${match[1]}
    num=${match[2]}
    new_branch="${prefix}-$((num + 1))"
    echo "curr branch prefix : $prefix"

    # Create and switch to new branch
    git checkout -b "$new_branch" || return 1
    echo "Created and switched to branch: $new_branch"
  else
    echo "Current branch name does not match pattern '<prefix>-<number>'."
    return 1
  fi
}

# =========================================================
# 5. RELIABLE GIT PROMPT ENGINE (FIXED)
# =========================================================

GIT_BRANCH_CACHE=""

_git_branch() {
  git rev-parse --is-inside-work-tree >/dev/null 2>&1 || return
  git symbolic-ref --quiet --short HEAD 2>/dev/null ||
  git rev-parse --short HEAD 2>/dev/null
}

_git_update() {
  local b="$(_git_branch)"
  if [[ -n "$b" ]]; then
    GIT_BRANCH_CACHE="$b"
  else
    GIT_BRANCH_CACHE=""
  fi
}

autoload -U add-zsh-hook

# runs before each prompt (safe + fast)
_git_precmd() {
  _git_update
}

add-zsh-hook precmd _git_precmd


# =========================================================
# Change cursor shape depending on mode
# =========================================================
function zle-keymap-select {
  if [[ $KEYMAP == vicmd ]]; then
    # Command mode: steady block
    echo -ne '\e[2 q'
    #MODE_INDICATOR="(cmd)"
  else
    # Insert mode: blinking bar
    echo -ne '\e[6 q'
    #MODE_INDICATOR="(ins)"
  fi
  zle reset-prompt
}
zle -N zle-keymap-select

# Also set cursor shape on shell startup
function zle-line-init {
  zle -K viins
  echo -ne '\e[6 q'
  #MODE_INDICATOR="(ins)"
}
zle -N zle-line-init

# Ensure cursor resets on exit
function reset-cursor {
  echo -ne '\e[0 q'
}
precmd_functions+=(reset-cursor)

# =========================================================
# 6. CLEAN PROMPT (NO SPAM, NO BLANK NOISE)
# =========================================================

setopt PROMPT_SUBST

PROMPT='%F{cyan}%d%f %F{yellow}${GIT_BRANCH_CACHE:+$GIT_BRANCH_CACHE }%f%F{green}→%f '

# =========================================================
# 7. ZOXIDE
# =========================================================
eval "$(/opt/homebrew/bin/zoxide init zsh)"
alias zq="zoxide query -ls"

# =========================================================
# 8. OPTIONAL TOOLCHAINS (SAFE)
# =========================================================
export PYENV_ROOT="$HOME/.pyenv"

export PNPM_HOME="$HOME/Library/pnpm"
case ":$PATH:" in
  *":$PNPM_HOME:"*) ;;
  *) export PATH="$PNPM_HOME:$PATH" ;;
esac

export BUN_INSTALL="$HOME/.bun"
export PATH="$BUN_INSTALL/bin:$PATH"

# =========================================================
# 9. Q POST BLOCK (KEEP BOTTOM)
# =========================================================
#[[ -f "${HOME}/Library/Application Support/amazon-q/shell/zshrc.post.zsh" ]] &&
#  builtin source "${HOME}/Library/Application Support/amazon-q/shell/zshrc.post.zsh"

eval "$(mise activate zsh)"

# Use fzf for directory navigation
function cd() {
  if [[ $# -gt 0 ]]; then
    builtin cd "$@"
  else
    local dir
    dir=$(find ${1:-.} -path '*/\.*' -prune -o -type d -print 2> /dev/null | fzf +m) && builtin cd "$dir"
  fi
}

# gpo: Push current branch to origin
gpo() {
    # Ensure we're inside a Git repository
    if ! git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
        echo "❌ Not inside a Git repository."
        return 1
    fi

    # Get the current branch name
    local branch
    branch=$(git symbolic-ref --short HEAD 2>/dev/null)

    # Handle detached HEAD state
    if [[ -z "$branch" ]]; then
        echo "❌ Detached HEAD state — cannot determine branch."
        return 1
    fi

    echo "🚀 Pushing branch '$branch' to origin..."
    git push origin "$branch"
}


# ==========================================
# FZF CONFIGURATION
# ==========================================

export FZF_DEFAULT_OPTS="
  --height 80%
  --layout=reverse
  --border=rounded
  --info=inline
  --margin=1
  --padding=1
  --cycle
  --multi
  --prompt='❯ '
  --pointer='▶'
  --marker='✓'
  --bind='f2:select-all'
  --bind='f3:deselect-all'
  --bind='f4:toggle-preview'
"

# ==========================================
# FILE SEARCH
# ==========================================

if command -v fd >/dev/null 2>&1; then
  export FZF_DEFAULT_COMMAND='fd --type f --hidden --follow --exclude .git --exclude node_modules --exclude .cache'
  export FZF_CTRL_T_COMMAND="$FZF_DEFAULT_COMMAND"
else
  export FZF_DEFAULT_COMMAND="find . -type f -not -path '*/.git/*' -not -path '*/node_modules/*'"
  export FZF_CTRL_T_COMMAND="$FZF_DEFAULT_COMMAND"
fi

export FZF_CTRL_T_OPTS="
  --preview 'cat {} 2>/dev/null | head -100'
  --preview-window='right:50%:wrap'
"

# ==========================================
# DIRECTORY SEARCH
# ==========================================

if command -v fd >/dev/null 2>&1; then
  export FZF_ALT_C_COMMAND='fd --type d --hidden --follow --exclude .git --exclude node_modules --exclude .cache'
else
  export FZF_ALT_C_COMMAND="find . -type d -not -path '*/.git/*' -not -path '*/node_modules/*'"
fi

export FZF_ALT_C_OPTS="
  --preview 'ls -lah {}'
  --preview-window='right:50%'
"

# ==========================================
# HISTORY SEARCH
# ==========================================

export FZF_CTRL_R_OPTS="
  --preview-window=hidden
  --no-sort
"

# ==========================================
# CUSTOM FUNCTIONS
# ==========================================

# Find file and open with nvim
fe() {
  local file
  file=$(fzf --preview 'cat {} 2>/dev/null | head -100') || return
  nvim "$file"
}

vf() {
  local selected
  local -a files
  selected=$(fd -HI -t f . |
    fzf --preview 'cat {} 2>/dev/null | head -100') || return
  files=("${(@f)selected}")
  vi "${files[@]}"
}

# Find directory and cd into it
fcd() {
  local dir
  dir=$(fzf --walker=dir --preview 'ls -lah {}') || return
  cd "$dir"
}

# Git branch search
fbr() {
  local branch
  branch=$(git branch --all --sort=-committerdate |
    sed 's/^[* ]*//' |
    fzf) || return

  git switch "${branch#remotes/origin/}"
}

# Git commit search
fshow() {
  local commit
  commit=$(git log --oneline --decorate |
    fzf --preview 'git show --stat --oneline {1}') || return

  git show --color=always "${commit%% *}"
}


# Add this to your ~/.zshrc
gwa() {
    # Example: create a new git worktree with validation
    if [ $# -lt 3 ]; then
        echo "Usage: gwa <path> -b <new-branch> origin/<branch>"
        return 1
    fi

    local path="$1"
    local newbranch="$2"
    local branch="$3"

    # Check if inside a git repo
    #if ! git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
    if ! git rev-parse --abbrev-ref HEAD >/dev/null 2>&1; then
        echo "❌ Not inside a Git repository."
        return 1
    fi

    echo "Adding worktree at '$path' for branch '$branch'..."
    git worktree add "$path" -b "$newbranch" "$branch" 
}


# ==========================================
# FZF ZSH INTEGRATION
# ==========================================

if command -v fzf >/dev/null 2>&1; then
  eval "$(fzf --zsh)"
fi

#zsh completion
#[[ -r /opt/homebrew/share/zsh-autosuggestions/zsh-autosuggestions.zsh ]] &&
#  source /opt/homebrew/share/zsh-autosuggestions/zsh-autosuggestions.zsh

_fzf_command_complete() {
  local candidates preview
  case "$BUFFER" in
    'cd ')
      candidates=$FZF_ALT_C_COMMAND
      preview='ls -lah {}'
      ;;
    *' ')
      candidates='fd -HI .'
      preview='cat {} 2>/dev/null | head -100'
      ;;
    *)
      return 0
      ;;
  esac

  local selected
  selected=$(eval "$candidates" |
    fzf --no-multi --preview "$preview" --preview-window='right:50%') || return
  BUFFER+="${(q)selected}"
  CURSOR=${#BUFFER}
}

zle -N _fzf_command_complete
bindkey -M viins '^[o' _fzf_command_complete
bindkey -M vicmd '^[o' _fzf_command_complete

