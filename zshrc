# Summary:
# - vi mode enabled, with fast ESC
# - Ctrl-A / Ctrl-E: jump to start / end of line in insert mode
# - Alt-.: insert last word from previous command
# - `v` in normal mode: edit current command in vim
# - Alt-s: prepend `sudo` to current command
# - `y` / `Y` in normal mode: yank to system clipboard
# - Ctrl-y: accept autosuggestion
# - Up / Down or `k` / `j`: history substring search
# - fzf enabled for file/dir picking with previews
# - lazy-load nvm on first `node` / `npm` / `npx` / `nvm`

export LANG=en_US.UTF-8
if [ -d "$HOME/bin" ] ; then
  PATH="$HOME/bin:$PATH"
fi
if [ -d "$HOME/.local/bin" ] ; then
  PATH="$HOME/.local/bin:$PATH"
fi
if [ -d "$HOME/.cargo/bin" ] ; then
  PATH="$HOME/.cargo/bin:$PATH"
fi
if [ -d "$HOME/code/tools/bin" ] ; then
  PATH="$HOME/code/tools/bin:$PATH"
fi

# Ignore the XOFF/XON characters (typically Ctrl-S for XOFF to pause output, Ctrl-Q for XON to resume)
stty -ixon

export GPG_TTY="${TTY:-$(tty)}"

##### PERF #####
setopt NO_BEEP
setopt NO_HUP
setopt INTERACTIVE_COMMENTS

# Avoid slow compinit on every shell
autoload -Uz compinit
if [[ -n ~/.zcompdump(#qN.mh+24) ]]; then
  compinit
else
  compinit -C
fi

# Vi mode
export EDITOR=vim
export VISUAL=vim
export KEYTIMEOUT=5 # Delay in 10ms units for key sequences (default = 40, i.e. 400ms)
bindkey -v

# Auto-suggest
# if [[ -f ~/.zsh/plugins/zsh-autosuggestions/zsh-autosuggestions.zsh ]]; then
#   source ~/.zsh/plugins/zsh-autosuggestions/zsh-autosuggestions.zsh
#   bindkey '^y' autosuggest-accept
#   bindkey -M viins '^y' autosuggest-accept
# fi

# Restore some useful bindings
bindkey -M viins '^A' beginning-of-line
bindkey -M viins '^E' end-of-line
bindkey -M viins '^[.' insert-last-word
bindkey -M viins '^?' backward-delete-char
bindkey -M viins '^H' backward-delete-char
bindkey -M viins '^W' backward-kill-word
bindkey -M viins '^U' backward-kill-line

# Edit command line in vim with v
autoload -Uz edit-command-line
zle -N edit-command-line
bindkey -M vicmd 'v' edit-command-line

# Insert sudo before the command
sudo-command-line() {
  [[ -z $BUFFER ]] && zle up-history
  BUFFER="sudo $BUFFER"
  zle end-of-line
}
zle -N sudo-command-line
bindkey '^[s' sudo-command-line

# Yank to clipboard (native Wayland tool when available, xclip on X11)
function vi-yank-clipboard {
  zle vi-yank
  if [[ -n "$WAYLAND_DISPLAY" ]] && (( $+commands[wl-copy] )); then
    print -rn -- "$CUTBUFFER" | wl-copy
  else
    print -rn -- "$CUTBUFFER" | xclip -selection clipboard
  fi
}
zle -N vi-yank-clipboard

bindkey -M vicmd 'y' vi-yank-clipboard
bindkey -M vicmd 'Y' vi-yank-clipboard

##### History #####
HISTFILE="$HOME/.zsh_history"
HISTSIZE=120000
SAVEHIST=100000

setopt EXTENDED_HISTORY
setopt INC_APPEND_HISTORY_TIME
setopt HIST_FCNTL_LOCK
unsetopt SHARE_HISTORY

# Hygiene options
setopt HIST_EXPIRE_DUPS_FIRST
setopt HIST_IGNORE_ALL_DUPS
setopt HIST_FIND_NO_DUPS
setopt HIST_IGNORE_SPACE
setopt HIST_SAVE_NO_DUPS
setopt HIST_REDUCE_BLANKS
setopt HIST_VERIFY
# Unknown commands stay in session history only via _zsh_history_filter_invalid (~/.zsh/functions.zsh).

##### COMPLETION #####
zstyle ':completion:*' menu select
zstyle ':completion:*' matcher-list 'm:{a-z}={A-Za-z}'

##### FZF #####
if (( $+commands[fzf] )); then
  _fzf_cache="${XDG_CACHE_HOME:-$HOME/.cache}/zsh/fzf.zsh"
  if [[ ! -r "$_fzf_cache" || "$commands[fzf]" -nt "$_fzf_cache" ]]; then
    mkdir -p "${_fzf_cache:h}"
    fzf --zsh >| "$_fzf_cache"
  fi
  source "$_fzf_cache"
  unset _fzf_cache
fi
export FZF_DEFAULT_COMMAND='fd --type f --hidden --follow --no-ignore-vcs'
export FZF_CTRL_T_COMMAND="$FZF_DEFAULT_COMMAND"
export FZF_ALT_C_COMMAND='fd --type d --hidden --follow --no-ignore-vcs'

# Match the light Gruvbox terminal theme; Vim overrides fzf colors itself.
export BAT_THEME='gruvbox-light'
if [[ -n "$TMUX_IN_POPUP" ]]; then
  export FZF_DEFAULT_OPTS='--height 40% --style full --color=light'
else
  export FZF_DEFAULT_OPTS='--height 40% --tmux top,99% --border --style full --color=light'
fi
export FZF_CTRL_T_OPTS="
  --preview 'bat -n --color=always {}'
  --bind 'ctrl-/:change-preview-window(down|hidden|)'"
export FZF_ALT_C_OPTS="
  --preview 'tree -C {}'"

### Aliases
[[ -f ~/.zsh/aliases.zsh ]] && source ~/.zsh/aliases.zsh

### Prompt
[[ -f ~/.zsh/prompt.zsh ]] && source ~/.zsh/prompt.zsh

### Functions
[[ -f ~/.zsh/functions.zsh ]] && source ~/.zsh/functions.zsh
if (( $+functions[_zsh_history_filter_invalid] )); then
  autoload -Uz add-zsh-hook
  add-zsh-hook zshaddhistory _zsh_history_filter_invalid
fi

# Ruby
if [ -d /usr/local/share/chruby ] ; then
  source /usr/local/share/chruby/chruby.sh
  source /usr/local/share/chruby/auto.sh # Auto switch, per project: echo "ruby-2.7.6" > ~/.ruby-version
  # Check available local versions:
  # ls /opt/rubies'
  # Check available remote version
  # list_ruby_version
  # build and install a new version
  # build_ruby x.x.x
  chruby 4.0.9
fi

# Node, lazy
export NVM_DIR="$HOME/.nvm"
nvm() {
  unset -f nvm node npm npx
  [ -s "$NVM_DIR/nvm.sh" ] && . "$NVM_DIR/nvm.sh"
  nvm "$@"
}
node() { nvm; node "$@"; }
npm()  { nvm; npm "$@"; }
npx()  { nvm; npx "$@"; }

# Projects
export APP_USER_UID=$UID
export APP_GROUP_GID=$GID

# Load syntax highlighting last so it wraps all custom ZLE widgets and prompt hooks,
# followed by history-substring-search which depends on it.
[[ -f ~/.zsh/plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh ]] && source ~/.zsh/plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh

if [[ -f ~/.zsh/plugins/zsh-history-substring-search/zsh-history-substring-search.zsh ]]; then
  source ~/.zsh/plugins/zsh-history-substring-search/zsh-history-substring-search.zsh
  bindkey -M vicmd 'k' history-substring-search-up
  bindkey -M vicmd 'j' history-substring-search-down
  bindkey "$key[Up]" history-substring-search-up
  bindkey "$key[Down]" history-substring-search-down
fi
