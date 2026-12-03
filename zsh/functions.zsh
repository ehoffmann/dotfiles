mkcd() {
  mkdir -p "$1"
  cd "$1"
}

# -----------------------------------------------------------------------------
# linters
# -----------------------------------------------------------------------------

# Lint current diff or from $1 commit earlier
rubo() {
  if [ -n "$1" ]
  then
    git diff --name-status HEAD~"$1" HEAD | grep '^[A,M].*\.rb$' | cut -f2 | xargs -r rubocop --rails
  else
    git diff --name-only --diff-filter=d | grep '.rb$' | xargs -r rubocop --rails
  fi
}

# Lint cached
rubs() {
  git diff --name-only --cached --diff-filter=d | grep '.rb$' | xargs -r rubocop
}

rubsa() {
  git diff --name-only --cached --diff-filter=d | grep '.rb$' | xargs -r rubocop --auto-correct
}

build_ruby() {
  initial_dir="$(pwd)"
  emulate -L zsh
  set -euo pipefail

  if [ $# -ne 1 ]; then
    echo "Error: Ruby version not specified."
    echo "Usage: build_ruby <version>"
    return 1
  fi

  version="$1"
  major_minor_version="${version%.*}"
  workdir="$(mktemp -d)"

  cleanup() {
    sudo rm -rf "$workdir"
  }
  trap cleanup EXIT INT TERM

  cd "$workdir"

  wget -q --show-progress \
    "https://cache.ruby-lang.org/pub/ruby/${major_minor_version}/ruby-${version}.tar.xz"

  tar -xJf "ruby-${version}.tar.xz"
  cd "ruby-${version}"

  CFLAGS="-O3 -march=native -flto" \
  CXXFLAGS="-O3 -march=native -flto" \
  LDFLAGS="-flto" \
    ./configure --prefix="/opt/rubies/ruby-${version}" --enable-yjit

  make -j"$(nproc)"
  sudo make install
  cd "$initial_dir"
}

list_ruby_versions() {
  emulate -L zsh
  set -euo pipefail
  base_url="http://cache.ruby-lang.org/pub/ruby/index.txt"

  curl -fsSL http://cache.ruby-lang.org/pub/ruby/index.txt |
    rg 'ruby-[0-9]+\.[0-9]+\.[0-9]+\.tar\.xz' |
    sed 's/^ruby-//; s/\t.*//' |
    sort -uV
}

# Delete branches merged into either staging or main, while preserving master, main, staging, and the current branch.
git-clean-branch() {
  git fetch --prune || return

  {
    git show-ref --verify --quiet refs/heads/staging &&
      git branch --merged staging

    git show-ref --verify --quiet refs/heads/main &&
      git branch --merged main
  } |
    grep -Ev '^\*|^[[:space:]]*(master|main|staging)$' |
    sort -u |
    xargs -r git branch -d
}

git-list-mj() {
  local repo

  for repo in \
    ~/code/mj-fleet-backend \
    ~/code/mj-fleet-backend_{1..5}
  do
    [[ -d "$repo/.git" ]] || continue

    printf '\n\033[1;35m%s\033[0m' "$repo"

    if ! git -C "$repo" diff --quiet ||
       ! git -C "$repo" diff --cached --quiet; then
      printf ' \033[1;31m[dirty]\033[0m'
    fi

    printf '\n'

    git -C "$repo" for-each-ref \
      --sort=-committerdate \
      --color=always \
      --format='%(if)%(HEAD)%(then)%(color:bold green)* %(else)  %(end)%(color:bold yellow)%(refname:short)%(color:reset) %(color:cyan)%(upstream:short)%(color:reset) %(color:red)%(upstream:trackshort)%(color:reset)  %(color:blue)%(committerdate:relative)%(color:reset)  %(color:dim white)%(authorname)%(color:reset)  %(subject)' \
      refs/heads/
  done
}

update-mj-repos() {
  local repo branch
  local -a repos=(
    ~/code/mj-fleet-backend
    ~/code/mj-fleet-backend_{1..6}
  )

  for repo in "${repos[@]}"; do
    print
    print -P "%F{magenta}%B==> ${repo}%b%f"

    if ! git -C "$repo" rev-parse --git-dir >/dev/null 2>&1; then
      print -P "%F{red}Not a Git repository; skipping.%f"
      continue
    fi

    (
      cd "$repo" || exit 1

      print -P "%F{cyan}Fetching backend...%f"
      git fetch --prune || exit 1

      branch=$(git branch --show-current)

      if [[ "$branch" == main ]]; then
        print -P "%F{cyan}Updating backend main...%f"
        git pull --ff-only origin main || exit 1
      else
        print -P "%F{yellow}Backend on '$branch'; not pulling main.%f"
      fi

      print -P "%F{cyan}Cleaning backend branches...%f"
      git-clean-branch || exit 1

      if ! git -C spa rev-parse --git-dir >/dev/null 2>&1; then
        print -P "%F{yellow}No SPA Git repository; skipping SPA.%f"
        exit 0
      fi

      cd spa || exit 1

      print -P "%F{cyan}Fetching SPA...%f"
      git fetch --prune || exit 1

      branch=$(git branch --show-current)

      if [[ "$branch" == main ]]; then
        print -P "%F{cyan}Updating SPA main...%f"
        git pull --ff-only origin main || exit 1
      else
        print -P "%F{yellow}SPA on '$branch'; not pulling main.%f"
      fi

      print -P "%F{cyan}Cleaning frontend branches...%f"
      git-clean-branch || exit 1

      print -P "%F{green}%B✓ Repository processed%b%f"
    ) || print -P "%F{red}%B✗ Update failed for ${repo}%b%f"
  done
}

# Switch git local branches with fzf
git-switch() {
  local branch
  branch=$(git branch --format='%(refname:short)' |
    sort -u |
    fzf --prompt='Git branch> ') || return

  git switch "$branch" 2>/dev/null
}

# list-branch() {
#   local email="$(git config user.email)"
#
#   git log main --first-parent --merges --format='%H' |
#   while read -r merge; do
#       if git rev-list --author="$email" "$merge^1..$merge^2" |
#          grep -q .; then
#           git show -s --format='%h %ad %s' --date=short "$merge"
#       fi
#   done
# }

list-contrib-branch() {
  local branch
  if git show-ref --verify --quiet refs/heads/main; then
      branch="main"
  elif git show-ref --verify --quiet refs/heads/staging; then
      branch="staging"
  elif git show-ref --verify --quiet refs/heads/master; then
      branch="master"
  else
      echo "Neither main nor staging nor master branch found" >&2
      return 1
  fi

  local email="$(git config user.email)"

  git log "$branch" --first-parent --merges --format='%H' |
  while read -r merge; do
      if git rev-list --author="$email" "$merge^1..$merge^2" |
         grep -q .; then
          git show -s --format='%h %ad %s' --date=short "$merge"
      fi
  done
}

gbs() {
  branch=$(git branch --format='%(refname:short)' | fzf) || return
  [ -n "$branch" ] || return
  git checkout "$branch"
}

# -----------------------------------------------------------------------------
# history
# -----------------------------------------------------------------------------

# Keep unknown commands in session history (for quick Up-arrow fixes),
# but do not write them to $HISTFILE (return 2).
_zsh_history_filter_invalid() {
  emulate -L zsh
  setopt extended_glob

  local -a words
  words=(${(Z+Cn+)1})
  (( ${#words} == 0 )) && return 0

  local i=1 raw word
  while (( i <= ${#words} )); do
    raw=$words[i]

    # Skip leading environment variable assignments (e.g. FOO=bar cmd).
    if [[ $raw == [A-Za-z_][A-Za-z0-9_]#(|+)=* ]]; then
      # Array assignment like VAR=(a b) is a standalone assignment.
      [[ $raw == *='('* || ( $raw == *= && ${words[i+1]} == '(' ) ]] && return 0
      (( i++ ))
      continue
    fi

    # Skip precommand modifiers to validate the actual command behind them.
    case $raw in
      sudo|env|noglob|nocorrect|command|builtin|exec|time|-)
        # Do not attempt to parse modifier flags (e.g. sudo -u user, command -v).
        [[ -z ${words[i+1]} || ${words[i+1]} == -* ]] && return 0
        (( i++ ))
        continue
        ;;
    esac
    break
  done

  # Standalone variable assignment (e.g. FOO=bar).
  (( i > ${#words} )) && return 0

  # Function definition (e.g. foo() { ... }).
  [[ ${words[i+1]} == '(' ]] && return 0

  # Subshell, arithmetic evaluation, redirection, =cmd, separator, or dynamic command.
  case $raw in
    '('|'(('|'<'*|'>'*|'='*|';'|'&&'|'||'|'|'|'|&'|'&'|*'$'*|*'`'*)
      return 0
      ;;
  esac

  word=${(Q)raw}
  [[ $word == '~/'* ]] && word="$HOME/${word:2}"

  whence -- "$word" >/dev/null 2>&1 || return 2
  return 0
}

# -----------------------------------------------------------------------------
# ssh
# -----------------------------------------------------------------------------

# Classify an SSH target as prod, staging, or remote using both the argument
# and the resolved HostName from ~/.ssh/config.
_ssh_target_env() {
  local target="" resolved_host="" arg
  local -a args=("$@")
  local i=1

  while (( i <= ${#args[@]} )); do
    arg="${args[i]}"
    case "$arg" in
      --)
        (( i++ ))
        target="${args[i]:-}"
        break
        ;;
      -B|-b|-c|-D|-E|-e|-F|-I|-i|-J|-L|-l|-m|-O|-o|-P|-p|-Q|-R|-S|-W|-w)
        (( i += 2 ))
        ;;
      -*)
        (( i++ ))
        ;;
      *)
        target="$arg"
        break
        ;;
    esac
  done

  resolved_host=$(command ssh -G "$@" 2>/dev/null | awk '$1 == "hostname" { print $2; exit }')
  local haystack="${(L):-$target $resolved_host}"

  case "$haystack" in
    *staging*|*preprod*|*pre-prod*|*pre_prod*)
      print -r -- "staging"
      ;;
    *prod*|*production*)
      print -r -- "prod"
      ;;
    *)
      print -r -- "remote"
      ;;
  esac
}

# Switch the tmux pane to Gruvbox Dark while running an interactive SSH session,
# with stronger border/background warnings for staging and prod hosts.
ssh() {
  if [[ -n "${TMUX:-}" && -n "${TMUX_PANE:-}" && -t 1 ]]; then
    local ssh_env="$(_ssh_target_env "$@")"

    case "$ssh_env" in
      prod)
        tmux set -p -t "$TMUX_PANE" window-active-style 'fg=#ebdbb2,bg=#421515' 2>/dev/null
        tmux set -p -t "$TMUX_PANE" window-style 'fg=#d5c4a1,bg=#4f2121' 2>/dev/null
        tmux set -p -t "$TMUX_PANE" pane-active-border-style 'fg=#fbf1c7,bg=#cc241d' 2>/dev/null
        tmux set -p -t "$TMUX_PANE" pane-border-style 'fg=#fbf1c7,bg=#9d0006' 2>/dev/null
        tmux set -p -t "$TMUX_PANE" @ssh_env 'prod' 2>/dev/null
        ;;
      staging)
        tmux set -p -t "$TMUX_PANE" window-active-style 'fg=#ebdbb2,bg=#282828' 2>/dev/null
        tmux set -p -t "$TMUX_PANE" window-style 'fg=#d5c4a1,bg=#3c3836' 2>/dev/null
        tmux set -p -t "$TMUX_PANE" pane-active-border-style 'fg=#fbf1c7,bg=#d79921' 2>/dev/null
        tmux set -p -t "$TMUX_PANE" pane-border-style 'fg=#fbf1c7,bg=#b57614' 2>/dev/null
        tmux set -p -t "$TMUX_PANE" @ssh_env 'staging' 2>/dev/null
        ;;
      *)
        tmux set -p -t "$TMUX_PANE" window-active-style 'fg=#ebdbb2,bg=#172e30' 2>/dev/null
        tmux set -p -t "$TMUX_PANE" window-style 'fg=#d5c4a1,bg=#233c3e' 2>/dev/null
        ;;
    esac

    {
      command ssh "$@"
    } always {
      tmux set -pu -t "$TMUX_PANE" window-active-style 2>/dev/null
      tmux set -pu -t "$TMUX_PANE" window-style 2>/dev/null
      tmux set -pu -t "$TMUX_PANE" pane-active-border-style 2>/dev/null
      tmux set -pu -t "$TMUX_PANE" pane-border-style 2>/dev/null
      tmux set -pu -t "$TMUX_PANE" @ssh_env 2>/dev/null
    }
  else
    command ssh "$@"
  fi
}

