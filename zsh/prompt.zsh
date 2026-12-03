setopt promptsubst

function _vi_update_prompt() {
  if [[ $KEYMAP == vicmd ]]; then
    # VI_PROMPT_ARROW='❮'
    # VI_PROMPT_ARROW='# [cmd]'
    VI_MODE_CHAR='[c] '
  else
    # VI_PROMPT_ARROW='❯'
    # VI_PROMPT_ARROW='#'
    VI_MODE_CHAR=''
  fi
}

function zle-keymap-select {
  _vi_update_prompt
  zle reset-prompt
}
zle -N zle-keymap-select

# Pure-Zsh upward walk to find the Git root (zero forks outside repos).
function _prompt_find_git_root() {
  local dir="${1%/}"
  REPLY=""

  [[ -n "$dir" && "$dir" != */.git && "$dir" != */.git/* ]] || return 1

  while [[ -n "$dir" ]]; do
    if [[ -e "$dir/.git" ]]; then
      REPLY="$dir"
      return 0
    fi
    if [[ "$dir" == */* ]]; then
      dir="${dir%/*}"
    else
      break
    fi
  done

  if [[ -e "/.git" ]]; then
    REPLY="/"
    return 0
  fi
  return 1
}

# Runs in a background process substitution so precmd returns immediately.
function _prompt_git_worker() {
  local dir="$1" root="$2"
  local git_dir="" branch_oid="" branch_head="" branch="" action="" dirty="" line=""

  if [[ -d "$root/.git" ]]; then
    git_dir="$root/.git"
  elif [[ -f "$root/.git" ]]; then
    IFS= read -r line < "$root/.git"
    if [[ "$line" == "gitdir: "* ]]; then
      git_dir="${line#gitdir: }"
      [[ "$git_dir" == /* ]] || git_dir="$root/$git_dir"
    fi
  fi

  if [[ -n "$git_dir" ]]; then
    if [[ -d "$git_dir/rebase-merge" || -d "$git_dir/rebase-apply" ]]; then
      action="rebase"
    elif [[ -f "$git_dir/MERGE_HEAD" ]]; then
      action="merge"
    elif [[ -f "$git_dir/CHERRY_PICK_HEAD" ]]; then
      action="cherry-pick"
    elif [[ -f "$git_dir/REVERT_HEAD" ]]; then
      action="revert"
    elif [[ -f "$git_dir/BISECT_LOG" ]]; then
      action="bisect"
    fi
  fi

  local status_out
  status_out="$(git -C "$dir" --no-optional-locks status --porcelain=v2 --branch --ignore-submodules=dirty 2>/dev/null)" || return 0

  while IFS= read -r line; do
    case "$line" in
      "# branch.oid "*)
        branch_oid="${line#\# branch.oid }"
        ;;
      "# branch.head "*)
        branch_head="${line#\# branch.head }"
        ;;
      "# "*)
        ;;
      ?*)
        dirty=' %F{yellow}*%f'
        break
        ;;
    esac
  done <<< "$status_out"

  if [[ "$branch_head" == "(detached)" ]]; then
    if [[ -n "$branch_oid" && "$branch_oid" != "(initial)" ]]; then
      branch="${branch_oid:0:7}"
    fi
  else
    branch="$branch_head"
  fi

  [[ -n "$branch" ]] || return 0
  branch="${branch//\%/%%}"
  print -r -- "%F{cyan}⎇ ${branch}${action:+|$action}%f${dirty}"
}

function _prompt_git_cancel() {
  if [[ -n "${_PROMPT_GIT_FD:-}" ]]; then
    zle -F "$_PROMPT_GIT_FD" 2>/dev/null
    exec {_PROMPT_GIT_FD}<&- 2>/dev/null
    _PROMPT_GIT_FD=""
  fi
  if [[ -n "${_PROMPT_GIT_PID:-}" ]]; then
    kill -TERM "$_PROMPT_GIT_PID" 2>/dev/null
    _PROMPT_GIT_PID=""
  fi
}

function _prompt_git_async_callback() {
  local fd="$1"
  local result=""
  IFS= read -r -u "$fd" result
  zle -F "$fd" 2>/dev/null
  exec {fd}<&- 2>/dev/null

  if [[ "$fd" == "${_PROMPT_GIT_FD:-}" ]]; then
    _PROMPT_GIT_FD=""
    _PROMPT_GIT_PID=""
    _PROMPT_GIT_PWD="$PWD"
    if [[ "$result" != "${_PROMPT_GIT_INFO:-}" ]]; then
      _PROMPT_GIT_INFO="$result"
      zle && zle reset-prompt
    fi
  fi
}

_prompt_git_cancel
_PROMPT_GIT_INFO=""
_PROMPT_GIT_PWD=""

precmd() {
  local st=$?
  if (( st == 0 )); then
    # PROMPT_ARROW_COLOR='%F{15}' # Bright white
    PROMPT_ARROW_COLOR='%F{white}' # Bright white
  else
    PROMPT_ARROW_COLOR='%F{9}' # Bright red
  fi
  _vi_update_prompt

  _prompt_git_cancel
  if [[ "$PWD" != "$_PROMPT_GIT_PWD" ]]; then
    _PROMPT_GIT_INFO=""
  fi

  if _prompt_find_git_root "$PWD"; then
    exec {_PROMPT_GIT_FD}< <(_prompt_git_worker "$PWD" "$REPLY")
    _PROMPT_GIT_PID=$!
    zle -F "$_PROMPT_GIT_FD" _prompt_git_async_callback
  else
    _PROMPT_GIT_INFO=""
    _PROMPT_GIT_PWD="$PWD"
  fi
}

# WDIR='%F{blue}%-1~...%1~%f'
WDIR='%F{blue}%.%f'
WDIR='%~'
PROMPT='${PROMPT_ARROW_COLOR}%#%f ${WDIR} %F{yellow}${VI_MODE_CHAR}%f'
RPROMPT='${_PROMPT_GIT_INFO}'
