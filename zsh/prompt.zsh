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

autoload -Uz vcs_info

zstyle ':vcs_info:*' enable git
zstyle ':vcs_info:git:*' formats '%F{cyan}⎇ %b%f'
zstyle ':vcs_info:git:*' actionformats '%F{cyan}⎇ %b|%a%f'

function git_dirty() {
  git rev-parse --is-inside-work-tree &>/dev/null &&
  [ -n "$(git status --porcelain)" ] &&
  echo ' %F{yellow}*%f'
}

precmd() {
  local st=$?
  vcs_info
  GIT_DIRTY="$(git_dirty)"
  if (( st == 0 )); then
    # PROMPT_ARROW_COLOR='%F{15}' # Bright white
    PROMPT_ARROW_COLOR='%F{white}' # Bright white
  else
    PROMPT_ARROW_COLOR='%F{9}' # Bright red
  fi
  _vi_update_prompt
}

# WDIR='%F{blue}%-1~...%1~%f'
WDIR='%F{blue}%.%f'
WDIR='%~'
PROMPT='${PROMPT_ARROW_COLOR}%#%f ${WDIR} %F{yellow}${VI_MODE_CHAR}%f'
RPROMPT='${vcs_info_msg_0_}${GIT_DIRTY}'
