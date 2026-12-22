[[ -r "$HOME/.local/bin/env" ]] && . "$HOME/.local/bin/env"
case ":$PATH:" in
    *":$HOME/.local/bin:"*) ;;
    *) export PATH="$HOME/.local/bin:$PATH" ;;
esac
if [[ -d "$HOME/.bun/bin" && ":$PATH:" != *":$HOME/.bun/bin:"* ]]; then
    export PATH="$HOME/.bun/bin:$PATH"
fi

export ZSH="$HOME/.oh-my-zsh"
zstyle ':omz:update' mode auto
zstyle ':omz:update' frequency 13

plugins=(git zsh-vi-mode docker gh httpie zoxide zsh-autosuggestions zsh-syntax-highlighting)
SHOW_AWS_PROMPT=false
ZVM_INIT_MODE=sourcing
if [[ -r "$ZSH/oh-my-zsh.sh" ]]; then
    source "$ZSH/oh-my-zsh.sh"
else
    autoload -Uz compinit colors
    compinit
    colors
fi

# Preferred editor for local and remote sessions
if command -v nvim &>/dev/null; then
  export EDITOR='nvim'
else
  export EDITOR='vim'
fi

setopt HIST_IGNORE_ALL_DUPS
setopt nosharehistory
HISTSIZE=10000
SAVEHIST=20000

if command -v eza &>/dev/null; then
    alias ll='eza -al --classify=auto --icons=auto'
    alias l='eza -l --classify=auto --icons=auto'
else
    alias ll='ls -alF'
    alias l='ls -lF'
fi

alias ..='cd ..'
alias ...='cd ../..'
alias ....='cd ../../..'

if [[ $OSTYPE == darwin* ]]; then
    alias clip=pbcopy
elif [[ -n $WAYLAND_DISPLAY ]] && command -v wl-copy >/dev/null; then
    alias clip=wl-copy
else
    alias clip='xclip -in -selection clipboard'
fi

alias nv='nvim'

if command -v batman &>/dev/null; then
    eval "$(batman --export-env)"
fi

if command -v kubecolor &>/dev/null; then
    alias kubectl=kubecolor
    alias k=kubecolor
fi

if command -v fzf &>/dev/null; then
    source <(fzf --zsh)
    export FZF_DEFAULT_COMMAND='rg --files'
    export FZF_CTRL_T_COMMAND="$FZF_DEFAULT_COMMAND"
    export FZF_DEFAULT_OPTS='--preview "bat --color=always {}"'
    export FZF_ALT_C_OPTS='--preview-window=hidden'
    export FZF_CTRL_R_OPTS='--preview-window=hidden'
fi

unalias bb 2>/dev/null || true
bb() {
    local branch
    branch=$(git for-each-ref --sort=-committerdate --format='%(refname:lstrip=2)' refs/heads/ |
        fzf --height=20% --preview-window=hidden) || return
    [[ -n $branch ]] && git switch -- "$branch"
}

alias review='nvim -c "CodeDiff origin/HEAD..."'
alias activate="source .venv/bin/activate"
alias wts="wt switch"

# See https://unix.stackexchange.com/questions/273529/shorten-path-in-zsh-prompt
PROMPT="%(?:%{$fg_bold[green]%}%1{❯%}:%{$fg_bold[red]%}%1{❯%}) %{$fg[cyan]%}%(5~|…/%4~|%~)%{$reset_color%} "

# Initialize uv completion if available
if command -v uv &>/dev/null; then
    eval "$(uv generate-shell-completion zsh)"
    eval "$(uvx --generate-shell-completion zsh)"
fi

export DOCKER_CLI_HINTS=false

# Load any machine-specific configuration
[[ -f ~/.zshrc.local ]] && source ~/.zshrc.local

if command -v wt >/dev/null 2>&1; then eval "$(command wt config shell init zsh)"; fi

# Mole shell completion
if output="$(mole completion zsh 2>/dev/null)"; then eval "$output"; fi
