#--------------------------------------------------------------------#
#                            environments                            #
#--------------------------------------------------------------------#

# zsh
export HISTFILE=$HOME/.zsh_history
export HISTSIZE=2000
export SAVEHIST=1000
export WORDCHARS='*?_-.[]~=&;!#$%^(){}<>'
export fpath=(~/.zsh/completions ~/.local/share/zsh/completions ~/.local/share/zsh/site-functions $fpath)

# lang
export LANG=en_US.UTF-8

# xdg
export XDG_CONFIG_DIRS=/etc/xdg
export XDG_CONFIG_HOME=$HOME/.config
export XDG_CACHE_HOME=$HOME/.cache
export XDG_DATA_HOME=$HOME/.local/share
export XDG_STATE_HOME=$HOME/.local/state

# editor
export EDITOR=vim

# gpg
export GPG_TTY=$TTY

# fzf
export FZF_PREVIEW_FILE_CMD='bat --color=always --style=numbers'
export FZF_PREVIEW_DIR_CMD='eza -1 --color=always'
export FZF_DEFAULT_COMMAND='fd --hidden --follow --exclude .git'
export FZF_DEFAULT_OPTS="\
  --height 40% --layout=reverse --border --bind ctrl-u:preview-up,ctrl-d:preview-down \
  --color=bg+:#313244,bg:#1E1E2E,spinner:#F5E0DC,hl:#F38BA8 \
  --color=fg:#CDD6F4,header:#F38BA8,info:#CBA6F7,pointer:#F5E0DC \
  --color=marker:#B4BEFE,fg+:#CDD6F4,prompt:#CBA6F7,hl+:#F38BA8 \
  --color=selected-bg:#45475A \
  --color=border:#6C7086,label:#CDD6F4
  --multi"
export FZF_CTRL_T_OPTS="--preview '$FZF_PREVIEW_FILE_CMD {}'"
export FZF_ALT_C_OPTS="--preview '$FZF_PREVIEW_DIR_CMD {}'"

# bin
export PATH=$HOME/.local/bin:$PATH

# apm
export APM_HOME=$HOME/.dotfiles/.apm

# npm
export NPM_CONFIG_PREFIX="$HOME/.local"

# pnpm
export PNPM_HOME="$HOME/.local/share/pnpm"
export PATH="$PNPM_HOME/bin:$PATH"

# go
export GOPATH=$HOME/go
export PATH=$GOPATH/bin:$PATH

# rust
export PATH=$HOME/.cargo/bin:$PATH

# haskell
export PATH=$HOME/.ghcup/bin:$PATH

# python
export PYTHONDONTWRITEBYTECODE=1
export PIPENV_VENV_IN_PROJECT=true
export PIPENV_VERBOSITY=-1

# dotnet
export PATH=$HOME/.dotnet/tools:$PATH

# AWS
export AWS_VAULT_BACKEND=pass


#--------------------------------------------------------------------#
#                               herdr                                #
#--------------------------------------------------------------------#

# mise (herdr is installed via mise, so activate it before launching herdr)
if command -v mise > /dev/null 2>&1; then
  eval "$(mise activate zsh)"
fi

# herdr: launch before p10k instant prompt, which points stdin at /dev/null
# and stdout at a file until init finishes, so a TUI started later hangs.
if [[ -z "$HERDR_ENV" ]] && command -v herdr > /dev/null 2>&1; then
  herdr
fi

# Enable Powerlevel10k instant prompt. Keep it above everything that is slow but below herdr.
# Initialization code that may require console input (password prompts, [y/n]
# confirmations, etc.) must go above this block; everything else may go below.
if [[ -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh" ]]; then
  source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh"
fi


#--------------------------------------------------------------------#
#                            zsh options                             #
#--------------------------------------------------------------------#

setopt emacs
setopt no_beep
setopt no_list_beep
setopt ignore_eof

setopt auto_cd
setopt auto_pushd
setopt pushd_ignore_dups

setopt share_history
setopt append_history
setopt hist_ignore_all_dups
setopt hist_ignore_dups
setopt hist_ignore_space
setopt hist_reduce_blanks

setopt auto_menu
setopt menu_complete
setopt complete_aliases
setopt auto_list
setopt list_packed
setopt list_types

zstyle ':completion:*' menu yes select
zstyle ':completion:*' matcher-list 'm:{a-z}={A-Z}'

setopt no_auto_remove_slash
setopt auto_param_slash
setopt auto_param_keys
setopt magic_equal_subst

# Run the compaudit security check only when the dump is older than 24h.
autoload -Uz compinit
() { if (( $# )); then compinit -C; else compinit; fi } ${ZDOTDIR:-$HOME}/.zcompdump(N.mh-24)


#--------------------------------------------------------------------#
#                               zinit                                #
#--------------------------------------------------------------------#

### Added by Zinit's installer
ZINIT_HOME="${XDG_DATA_HOME:-${HOME}/.local/share}/zinit/zinit.git"
[ ! -d $ZINIT_HOME ] && mkdir -p "$(dirname $ZINIT_HOME)"
[ ! -d $ZINIT_HOME/.git ] && git clone https://github.com/zdharma-continuum/zinit.git "$ZINIT_HOME"
source "${ZINIT_HOME}/zinit.zsh"

autoload -Uz _zinit
(( ${+_comps} )) && _comps[zinit]=_zinit

zinit ice depth=1; zinit light romkatv/powerlevel10k
zinit light zsh-users/zsh-completions
zinit light Aloxaf/fzf-tab
# Load widget-wrapping plugins after the first prompt; fzf-tab must load before them.
zinit wait lucid light-mode for \
  atload'_zsh_autosuggest_start' nocd zsh-users/zsh-autosuggestions \
  hlissner/zsh-autopair \
  zsh-users/zsh-syntax-highlighting
zstyle ':completion:*:git-checkout:*' sort false
zstyle ':completion:*:descriptions' format '[%d]'
zstyle ':completion:*' list-colors ${(s.:.)LS_COLORS}
zstyle ':completion:*' menu no
zstyle ':fzf-tab:complete:cd:*' fzf-preview 'eza -1 --color=always $realpath'
zstyle ':fzf-tab:*' fzf-flags --color=fg:1,fg+:2 --bind=tab:accept
zstyle ':fzf-tab:*' use-fzf-default-opts yes
zstyle ':fzf-tab:*' switch-group '<' '>'
zstyle ':fzf-tab:*' fzf-min-height 20


#--------------------------------------------------------------------#
#                             functions                              #
#--------------------------------------------------------------------#

function _exists_cmd() { type "$1" > /dev/null 2>&1; }

function _fzf_ghq() {
  local q=$([[ -n $BUFFER ]] && echo $BUFFER || echo '')
  local root=$(ghq root)
  local repo=$(ghq list | fzf --query "$q" --preview "$FZF_PREVIEW_DIR_CMD $root/{}")
  if [[ -n $repo ]] then
    BUFFER="cd $root/$repo"
    zle accept-line
  fi
  zle reset-prompt
}
zle -N _fzf_ghq

function _do_nothing() {}
zle -N _do_nothing

function gi() { curl -sLw "\n" https://www.toptal.com/developers/gitignore/api/$@ ;}

# WSL: move with / print Windows (Explorer) paths
if _exists_cmd wslpath; then
  # usage: wcd ['C:\Users\foo']  (quote it: the shell eats unquoted backslashes)
  # With no argument, goes to the Windows home (%USERPROFILE%, cached after first lookup).
  function wcd() {
    if (( $# > 1 )); then
      echo "usage: wcd ['<windows path>']" >&2
      return 1
    fi
    local target=$1
    if (( $# == 0 )); then
      if [[ -z $_WCD_WIN_HOME ]]; then
        # Run cmd.exe from a drive path to avoid its UNC-cwd warning
        _WCD_WIN_HOME=$(cd /mnt/c && /mnt/c/Windows/System32/cmd.exe /c 'echo %USERPROFILE%' 2>/dev/null | tr -d '\r')
        [[ -n $_WCD_WIN_HOME ]] || { echo "wcd: cannot resolve Windows home" >&2; return 1; }
      fi
      target=$_WCD_WIN_HOME
    fi
    local dir
    dir=$(wslpath -u "$target") || return
    cd "$dir"
  }
  function wpwd() { wslpath -w "${1:-$PWD}" ;}
fi


#--------------------------------------------------------------------#
#                             key binds                              #
#--------------------------------------------------------------------#

bindkey "^g" _fzf_ghq
bindkey "^d" _do_nothing
bindkey -r "^S"
[[ -t 0 ]] && stty -ixon


#--------------------------------------------------------------------#
#                               setup                                #
#--------------------------------------------------------------------#

if command -v herdr > /dev/null 2>&1; then
  source <(herdr completion zsh)
fi

if command -v jj > /dev/null 2>&1; then
  source <(COMPLETE=zsh jj)
fi

if command -v fzf > /dev/null 2>&1; then
  source <(fzf --zsh)
fi

if command -v zoxide > /dev/null 2>&1; then
  export _ZO_FZF_OPTS=($FZF_DEFAULT_OPTS "--preview '$FZF_PREVIEW_DIR_CMD {2..}'")
  eval "$(zoxide init zsh)"
fi

if command -v rg > /dev/null 2>&1; then
  source <(rg --generate=complete-zsh)
fi

if command -v yq > /dev/null 2>&1; then
  source <(yq completion zsh)
fi

if command -v xh > /dev/null 2>&1; then
  source <(xh --generate complete-zsh)
fi

if command -v sops > /dev/null 2>&1; then
  source <(sops completion zsh)
fi

# powerlevel10k (run `p10k configure` to regenerate ~/.p10k.zsh)
[[ -f ~/.p10k.zsh ]] && source ~/.p10k.zsh


#--------------------------------------------------------------------#
#                              aliases                               #
#--------------------------------------------------------------------#

if command -v eza > /dev/null 2>&1; then
  alias ls='eza --icons=auto'
  alias ll='eza --icons=auto -l --header --git-repos-no-status --time-style=long-iso'
  alias tree='eza -T --header --git-repos-no-status --git-ignore --time-style=long-iso'
fi
if command -v bat > /dev/null 2>&1; then
  alias cat='bat'
fi
if command -v zoxide > /dev/null 2>&1; then
  alias z='__zoxide_zi "$@"'
fi
if command -v nvim > /dev/null 2>&1; then
  alias vim='nvim'
  alias vi='nvim --noplugin -c "set nohlsearch" -c "set inccommand=" -c "highlight Normal ctermbg=none guibg=none"'
fi
if command -v g++ > /dev/null 2>&1; then
  alias g++="g++ -std=c++23 -Wall"
fi
if command -v pbcopy > /dev/null 2>&1; then
  alias clip='pbcopy'
fi
if command -v xsel > /dev/null 2>&1; then
  alias clip='xsel -bi'
fi
if command -v win32yank.exe > /dev/null 2>&1; then
  alias clip='win32yank.exe -i --crlf'
fi


#--------------------------------------------------------------------#
#                               local                                #
#--------------------------------------------------------------------#

if [[ -f ~/.zshrc.local ]]; then
  source ~/.zshrc.local
fi
