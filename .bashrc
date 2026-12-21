[[ $- == *i* ]] || return

[[ -r "$HOME/.local/bin/env" ]] && . "$HOME/.local/bin/env"
case ":$PATH:" in
    *":$HOME/.local/bin:"*) ;;
    *) export PATH="$HOME/.local/bin:$PATH" ;;
esac
if [[ -d "$HOME/.bun/bin" && ":$PATH:" != *":$HOME/.bun/bin:"* ]]; then
    export PATH="$HOME/.bun/bin:$PATH"
fi
[[ -r "$HOME/.cargo/env" ]] && . "$HOME/.cargo/env"

HISTCONTROL=ignoreboth:erasedups
HISTSIZE=10000
HISTFILESIZE=20000
shopt -s histappend checkwinsize

[[ -x /usr/bin/lesspipe ]] && eval "$(SHELL=/bin/sh lesspipe)"
if [[ -z $debian_chroot && -r /etc/debian_chroot ]]; then
    debian_chroot=$(< /etc/debian_chroot)
fi

export PROMPT_DIRTRIM=6
if tput setaf 1 &>/dev/null; then
    PS1='${debian_chroot:+($debian_chroot)}\[\e[01;32m\]\u\[\e[00m\]:\[\e[01;34m\]\w\[\e[00m\]\$ '
else
    PS1='${debian_chroot:+($debian_chroot)}\u:\w\$ '
fi
case "$TERM" in
    xterm*|rxvt*) PS1="\[\e]0;${debian_chroot:+($debian_chroot)}\u@\h: \w\a\]$PS1" ;;
esac

if command -v dircolors >/dev/null; then
    if [[ -r ~/.dircolors ]]; then
        eval "$(dircolors -b ~/.dircolors)"
    else
        eval "$(dircolors -b)"
    fi
    alias ls='ls --color=auto'
    alias grep='grep --color=auto'
    alias fgrep='fgrep --color=auto'
    alias egrep='egrep --color=auto'
fi

if command -v eza &>/dev/null; then
    alias ll='eza -alF --icons'
    alias l='eza -lF --icons'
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

[[ -r ~/.bash_aliases ]] && . ~/.bash_aliases

if ! shopt -oq posix; then
  if [ -f /usr/share/bash-completion/bash_completion ]; then
    . /usr/share/bash-completion/bash_completion
  elif [ -f /etc/bash_completion ]; then
    . /etc/bash_completion
  fi
fi

export EDITOR=nvim
alias nv='nvim'

if command -v batman &>/dev/null; then
    eval "$(batman --export-env)"
fi

if command -v kubecolor &>/dev/null; then
    alias kubectl=kubecolor
fi

if command -v fzf &>/dev/null; then
    if fzf_init=$(fzf --bash 2>/dev/null); then
        eval "$fzf_init"
    elif [[ -r /usr/share/doc/fzf/examples/key-bindings.bash ]]; then
        . /usr/share/doc/fzf/examples/key-bindings.bash
    fi
    unset fzf_init
    if command -v rg &>/dev/null; then
        export FZF_DEFAULT_COMMAND='rg --files'
        export FZF_CTRL_T_COMMAND="$FZF_DEFAULT_COMMAND"
    fi
    if command -v bat >/dev/null; then
        export FZF_DEFAULT_OPTS='--preview "bat --color=always {}"'
    elif command -v batcat >/dev/null; then
        export FZF_DEFAULT_OPTS='--preview "batcat --color=always {}"'
    fi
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

# Initialize zoxide if available
if command -v zoxide &>/dev/null; then
    eval "$(zoxide init bash)"
fi

# Load any machine-specific configuration
[[ -f ~/.bashrc.local ]] && source ~/.bashrc.local

if command -v wt >/dev/null 2>&1; then eval "$(command wt config shell init bash)"; fi
