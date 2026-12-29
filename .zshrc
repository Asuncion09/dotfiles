# ~/.zshrc

# ── PATH ──
typeset -U path
path=(
  "$HOME/.opencode/bin"
  "$HOME/.local/bin"
  "$HOME/.cargo/bin"
  $path
)

# fnm
FNM_PATH="/home/daniel/.local/share/fnm"
if [ -d "$FNM_PATH" ]; then
  export PATH="$FNM_PATH:$PATH"
  eval "$(fnm env --shell zsh)"
fi

# ── Opciones ──
setopt EXTENDED_GLOB AUTO_CD AUTO_PUSHD PUSHD_IGNORE_DUPS PUSHD_SILENT
setopt INTERACTIVE_COMMENTS COMPLETE_IN_WORD ALWAYS_TO_END

# ── Historial ──
HISTFILE="$HOME/.zsh_history"
HISTSIZE=50000
SAVEHIST=10000
setopt EXTENDED_HISTORY SHARE_HISTORY HIST_IGNORE_DUPS HIST_IGNORE_SPACE
setopt HIST_EXPIRE_DUPS_FIRST HIST_VERIFY

# ── Teclas ──
bindkey -e
autoload -Uz up-line-or-beginning-search down-line-or-beginning-search
zle -N up-line-or-beginning-search
zle -N down-line-or-beginning-search
[[ -n ${terminfo[kcuu1]} ]] && bindkey "${terminfo[kcuu1]}" up-line-or-beginning-search
[[ -n ${terminfo[kcud1]} ]] && bindkey "${terminfo[kcud1]}" down-line-or-beginning-search
[[ -n ${terminfo[khome]} ]] && bindkey "${terminfo[khome]}" beginning-of-line
[[ -n ${terminfo[kend]}  ]] && bindkey "${terminfo[kend]}"  end-of-line
[[ -n ${terminfo[kdch1]} ]] && bindkey "${terminfo[kdch1]}" delete-char
bindkey '^[[1;5C' forward-word
bindkey '^[[1;5D' backward-word

# Doble ESC = anteponer/quitar sudo
sudo-command-line() {
  [[ -z $BUFFER ]] && { BUFFER="$(fc -ln -1)"; BUFFER="${BUFFER# }"; CURSOR=${#BUFFER}; }
  if [[ $BUFFER == sudo\ * ]]; then
    BUFFER="${BUFFER#sudo }"
    (( CURSOR = CURSOR > 5 ? CURSOR - 5 : 0 ))
  else
    BUFFER="sudo $BUFFER"
    (( CURSOR += 5 ))
  fi
}
zle -N sudo-command-line
bindkey '\e\e' sudo-command-line

# ── Autocompletado (caché de 24 h) ──
autoload -Uz compinit
_zcomp="${XDG_CACHE_HOME:-$HOME/.cache}/zcompdump"
if [[ -n ${_zcomp}(#qN.mh+24) || ! -f $_zcomp ]]; then
  compinit -d "$_zcomp"
else
  compinit -C -d "$_zcomp"
fi
unset _zcomp

zstyle ':completion:*' menu select
zstyle ':completion:*' matcher-list 'm:{a-zA-Z}={A-Za-z}'
zstyle ':completion:*' list-colors "${(s.:.)LS_COLORS}"

# ── Aliases ──
alias ls='lsd --color=auto'
alias la='lsd -a'
alias ll='lsd -alFh'
alias l='lsd'
alias l.="lsd -A | grep -E '^\.'"

alias cd..='cd ..'
alias pdw='pwd'

alias icat="kitty +kitten icat"
alias cl="printf '\033[2J\033[3J\033[1;1H'"
alias adocker="sudo systemctl start docker.service"
alias sdocker="sudo systemctl status docker.service"
alias instala="sudo dnf install"
alias busca="sudo dnf search"
alias actualiza="sudo dnf upgrade"
alias rm="trash"

alias gst='git status'
alias ga='git add'
alias gaa='git add --all'
alias gcmsg='git commit -m'
alias gco='git checkout'
alias gcb='git checkout -b'
alias gsw='git switch'
alias gb='git branch'
alias gd='git diff'
alias gl='git pull'
alias gp='git push'
alias glog='git log --oneline --decorate --graph'

# ── ssh-agent ──
export SSH_ASKPASS=/usr/bin/ksshaskpass
export SSH_ASKPASS_REQUIRE=prefer

ssh-add -l > /dev/null 2>&1
if (( $? == 2 )); then
  # no hay agente accesible (variable vacía o socket muerto)
  export SSH_AUTH_SOCK="${XDG_RUNTIME_DIR:-/tmp}/ssh-agent.sock"
  ssh-add -l > /dev/null 2>&1
  if (( $? == 2 )); then
    rm -f "$SSH_AUTH_SOCK"
    ssh-agent -a "$SSH_AUTH_SOCK" > /dev/null
  fi
fi
ssh-add -l > /dev/null 2>&1 || ssh-add ~/.ssh/id_ed25519 2> /dev/null

# ── Starship (init cacheado) ──
if (( $+commands[starship] )); then
  _starship_cache="${XDG_CACHE_HOME:-$HOME/.cache}/starship-init.zsh"
  if [[ ! -s $_starship_cache || ${commands[starship]} -nt $_starship_cache ]]; then
    mkdir -p "${_starship_cache:h}"
    starship init zsh --print-full-init >| "$_starship_cache"
  fi
  source "$_starship_cache"
  unset _starship_cache
fi

# ── Plugins (sudo dnf install zsh-autosuggestions zsh-syntax-highlighting) ──
ZSH_AUTOSUGGEST_STRATEGY=(history)
ZSH_AUTOSUGGEST_BUFFER_MAX_SIZE=20
[[ -r /usr/share/zsh-autosuggestions/zsh-autosuggestions.zsh ]] \
  && source /usr/share/zsh-autosuggestions/zsh-autosuggestions.zsh

# Siempre al final
[[ -r /usr/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh ]] \
  && source /usr/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh

ZSH_HIGHLIGHT_STYLES[comment]='fg=#7a7a7a'


# Added by Antigravity CLI installer
export PATH="/home/daniel/.local/bin:$PATH"

# pnpm
export PNPM_HOME='/home/daniel/.local/share/pnpm'
case ":$PATH:" in
  ":$PNPM_HOME/bin:"*) ;;
  *) export PATH="$PNPM_HOME/bin:$PATH" ;;
esac
# pnpm end

# bun completions
[ -s "/home/daniel/.bun/_bun" ] && source "/home/daniel/.bun/_bun"

# bun
export BUN_INSTALL="$HOME/.bun"
export PATH="$BUN_INSTALL/bin:$PATH"
