# zshrc - mac

# =============================================================================
# Environment
# =============================================================================
export XDG_CONFIG_HOME="$HOME/.config"
export EDITOR='nvim'
export VISUAL='nvim'
export STARSHIP_CONFIG="$HOME/.config/starship/starship.toml"
# eza on macOS reads ~/Library/Application Support/eza unless this is set
export EZA_CONFIG_DIR="$HOME/.config/eza"

# =============================================================================
# PATH
# =============================================================================
# brew itself is put on PATH by the line in ~/.zprofile.
# ~/.local/bin holds clangd-wrapper, and links to Homebrew llvm's clangd and
# clang-format. Only those two are linked, so clang and clang++ stay Apple's.
export PATH="$HOME/.local/bin:$PATH"

# =============================================================================
# Zinit
# =============================================================================
ZINIT_HOME="${XDG_DATA_HOME:-${HOME}/.local/share}/zinit/zinit.git"
if [[ ! -d "$ZINIT_HOME" ]]; then
  mkdir -p "$(dirname $ZINIT_HOME)"
  git clone https://github.com/zdharma-continuum/zinit.git "$ZINIT_HOME"
fi
source "${ZINIT_HOME}/zinit.zsh"

# OMZ libraries
zinit snippet OMZL::git.zsh
zinit snippet OMZL::completion.zsh
zinit snippet OMZL::key-bindings.zsh
zinit snippet OMZL::history.zsh

# Plugins (turbo-loaded for fast startup)
zinit wait lucid for \
  OMZP::git \
  OMZP::command-not-found \
  OMZP::colored-man-pages

zinit wait lucid for \
  atinit"zicompinit; zicdreplay" \
  zdharma-continuum/fast-syntax-highlighting \
  atload"_zsh_autosuggest_start" \
  zsh-users/zsh-autosuggestions

# =============================================================================
# Aliases
# =============================================================================
alias vi='nvim'
alias vim='nvim'
alias sz='source ~/.zshrc'
alias ze='nvim ~/.zshrc'
alias ve='cd ~/.config/nvim/'
alias b='cd ..'

function cat() {
  # stdin, flags, and output into a pipe or file go to the real cat
  if [[ ! -t 1 || $# -eq 0 || $1 == -* ]]; then
    command cat "$@"
    return
  fi
  for f in "$@"; do
    if [[ "${f:e}" == "md" ]]; then
      glow -p "$f"
    else
      bat --theme=ansi --paging=never "$f"
    fi
  done
}

# eza (unset LS_COLORS so theme.yml takes effect)
unset LS_COLORS
setopt complete_aliases
alias ls='eza --icons=auto'
alias ll='eza -l --icons=auto --no-user --no-permissions'
alias la='eza -la --icons=auto'
alias lt='eza --tree --icons=auto --level=2'
# head makes eza see a pipe, so force color and icons only when printing to a terminal
lsn() {
  local when=never
  [[ -t 1 ]] && when=always
  eza --oneline --icons=$when --color=$when --sort=modified --reverse "$@" | head -n 5
}
alias ranger='yazi'

# =============================================================================
# Vi mode (ZLE)
# =============================================================================
# Placed after OMZL::key-bindings.zsh, which runs `bindkey -e`, and before
# starship init, which wraps an existing zle-keymap-select instead of replacing it.
bindkey -v
KEYTIMEOUT=1

# Editing keys vi insert mode drops. ^F/^E accept a zsh-autosuggestion: both
# widgets are in the plugin's default ZSH_AUTOSUGGEST_ACCEPT_WIDGETS.
bindkey -M viins '^?' backward-delete-char
bindkey -M viins '^H' backward-delete-char
bindkey -M viins '^A' beginning-of-line
bindkey -M viins '^E' end-of-line
bindkey -M viins '^K' kill-line
bindkey -M viins '^F' forward-char
bindkey -M viins '^B' backward-char
bindkey -M viins '^D' delete-char-or-list
bindkey -M viins '^Y' yank

autoload -Uz up-line-or-beginning-search down-line-or-beginning-search
zle -N up-line-or-beginning-search
zle -N down-line-or-beginning-search
bindkey -M viins '^P' up-line-or-beginning-search
bindkey -M viins '^N' down-line-or-beginning-search
bindkey -M vicmd 'k' up-line-or-beginning-search
bindkey -M vicmd 'j' down-line-or-beginning-search

# H and L for the line ends, as in nvim mappings.lua:88-89
bindkey -M vicmd 'H' vi-first-non-blank
bindkey -M vicmd 'L' vi-end-of-line
bindkey -M visual 'H' vi-first-non-blank
bindkey -M visual 'L' vi-end-of-line

# Text objects: ci( da" yi{
autoload -Uz select-bracketed select-quoted
zle -N select-bracketed
zle -N select-quoted
for m in visual viopp; do
  for c in {a,i}${(s..)^:-'()[]{}<>bB'}; do
    bindkey -M $m $c select-bracketed
  done
  for c in {a,i}{\',\",\`}; do
    bindkey -M $m $c select-quoted
  done
done

# vim-sandwich keys, as in nvim: saiw" sd" sr"'. `s` is unbound first so that it
# is a pure prefix, which is what lets the two-key sequence work at KEYTIMEOUT=1.
# nvim does the same thing in viml_conf/plugins.vim (nmap s <Nop>).
autoload -Uz surround
zle -N delete-surround surround
zle -N add-surround surround
zle -N change-surround surround
bindkey -rM vicmd 's'
bindkey -M vicmd 'sa' add-surround
bindkey -M vicmd 'sd' delete-surround
bindkey -M vicmd 'sr' change-surround
bindkey -M visual 'sa' add-surround

# gcc toggles a leading #, as vim-commentary does
setopt interactive_comments
bindkey -M vicmd 'gcc' vi-pound-insert

# J joins without moving the cursor, as nvim mappings.lua:189
function vi-join-keep-cursor {
  local pos=$CURSOR
  zle .vi-join
  CURSOR=$pos
}
zle -N vi-join-keep-cursor
bindkey -M vicmd 'J' vi-join-keep-cursor

# nvim maps insert-mode ^U and ^T to upcase/togglecase the current word
# (mappings.lua:8,11). Here those keys stay on their shell jobs: ^T is the fzf
# file widget and ^U clears the line, and command mode already has gUiw and g~iw.
bindkey -M viins '^U' kill-whole-line

# Tab-completion menu: hjkl instead of the arrow keys
zmodload -i zsh/complist
bindkey -M menuselect 'h' vi-backward-char
bindkey -M menuselect 'l' vi-forward-char
bindkey -M menuselect 'j' vi-down-line-or-history
bindkey -M menuselect 'k' vi-up-line-or-history
bindkey -M menuselect '^J' vi-down-line-or-history
bindkey -M menuselect '^K' vi-up-line-or-history
bindkey -M menuselect '^[' send-break

# Drop the current line into nvim; write and quit to run it
autoload -Uz edit-command-line
zle -N edit-command-line
bindkey -M viins '^X^E' edit-command-line
bindkey -M vicmd '^X^E' edit-command-line

# DECSCUSR: steady block in command mode, steady beam in insert mode
function zle-keymap-select zle-line-init {
  case $KEYMAP in
    vicmd)      print -n '\e[2 q' ;;
    viins|main) print -n '\e[6 q' ;;
  esac
}
function zle-line-finish { print -n '\e[6 q' }
zle -N zle-keymap-select
zle -N zle-line-init
zle -N zle-line-finish

# =============================================================================
# Prompt
# =============================================================================
eval "$(starship init zsh)"

# =============================================================================
# zoxide (smart cd)
# =============================================================================
eval "$(zoxide init zsh)"
# zinit.zsh:3239 aliases zi=zinit, and an alias beats zoxide's zi function.
# zinit is still reachable under its full name.
unalias zi 2>/dev/null

# =============================================================================
# fzf
# =============================================================================
source <(fzf --zsh)

# Frosted silver theme
export FZF_DEFAULT_OPTS="
  --color=bg+:#1a1a1a,bg:#000000,spinner:#808080,hl:#7AA2F7
  --color=fg:#d0d0d0,header:#7AA2F7,info:#808080,pointer:#ffffff
  --color=marker:#7AA2F7,fg+:#ffffff,prompt:#808080,hl+:#7AA2F7
  --color=border:#303030,gutter:#000000
  --border=rounded
  --height=40%
  --layout=reverse
  --prompt='  '
  --pointer='▶'
  --marker='✓'
  --bind='ctrl-j:down,ctrl-k:up'
  --bind='ctrl-d:half-page-down,ctrl-u:half-page-up'
  --bind='ctrl-f:page-down,ctrl-b:page-up'
  --bind='alt-g:first,alt-G:last'
  --bind='alt-j:preview-down,alt-k:preview-up'
  --bind='alt-d:preview-half-page-down,alt-u:preview-half-page-up'
  --bind='ctrl-/:toggle-preview'
"

# Use fd if available, fallback to find
if command -v fd &> /dev/null; then
  export FZF_DEFAULT_COMMAND='fd --type f --hidden --exclude .git'
  export FZF_CTRL_T_COMMAND="$FZF_DEFAULT_COMMAND"
  export FZF_ALT_C_COMMAND='fd --type d --hidden --exclude .git'
fi

# Preview for ctrl+t (file finder)
export FZF_CTRL_T_OPTS="--preview 'head -100 {}'"

eval "$(direnv hook zsh)"
eval "$(fnm env --use-on-cd --shell zsh)"

# Tint kitty background dark navy while an ssh session is open, reset on exit.
# Visual "you are on a remote box" cue; fires only inside kitty, leaves scp/rsync alone.
if [[ -n $KITTY_WINDOW_ID ]]; then
  ssh() {
    # Only when stdout is the terminal, so piped or redirected ssh output stays clean
    [[ -t 1 ]] && printf '\e]11;#0A1A2F\e\\'   # set background: dark navy (remote cue)
    command ssh "$@"
    local ret=$?
    [[ -t 1 ]] && printf '\e]111\e\\'          # reset background to configured default
    return $ret
  }
fi
