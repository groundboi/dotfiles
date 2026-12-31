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

alias review='nvim -c "CodeDiff origin/HEAD..."'
alias activate="source .venv/bin/activate"
alias wts="wt switch"

_devupdate_step() {
    local label=$1 log
    local yellow='' green='' red='' reset=''
    if [[ -t 1 && $TERM != dumb && -z $NO_COLOR ]]; then
        yellow=$'\e[33m' green=$'\e[32m' red=$'\e[31m' reset=$'\e[0m'
    fi
    shift
    # APT needs a live terminal for sudo and package confirmation prompts.
    if [[ $1 == --interactive ]]; then
        shift
        if "$@"; then
            printf '%-25s %s✓ done%s\n' "$label" "$green" "$reset"
            return 0
        fi
        printf '%-25s %s✗ failed%s\n' "$label" "$red" "$reset"
        return 1
    fi
    log=$(mktemp "${TMPDIR:-/tmp}/devupdate.XXXXXXXX") || return 1
    printf '%-25s ' "$label"
    [[ -t 1 ]] && printf '%supdating…%s' "$yellow" "$reset"
    if "$@" >"$log" 2>&1; then
        [[ -t 1 ]] && printf '\r%-25s ' "$label"
        printf '%s✓ done%s   \n' "$green" "$reset"
        command rm -f -- "$log"
    else
        [[ -t 1 ]] && printf '\r%-25s ' "$label"
        printf '%s✗ failed%s  %s\n' "$red" "$reset" "$log"
        return 1
    fi
}

_devupdate_zsh_plugins() {
    local plugin dir result=0
    for plugin in zsh-vi-mode zsh-autosuggestions zsh-syntax-highlighting; do
        dir="${ZSH_CUSTOM:-$ZSH/custom}/plugins/$plugin"
        [[ -d "$dir/.git" ]] || continue
        print -r -- "Updating $plugin"
        git -C "$dir" pull --ff-only || result=1
    done
    return "$result"
}

devupdate() {
    local result=0
    if [[ -x "$HOME/.local/bin/mise" && ! -L "$HOME/.local/bin/mise" ]]; then
        _devupdate_step mise "$HOME/.local/bin/mise" self-update --yes --no-plugins || result=1
    fi
    if command -v brew &>/dev/null; then
        _devupdate_step Homebrew brew update &&
            _devupdate_step "Homebrew packages" brew upgrade || result=1
    fi
    # Match ID exactly. Derivatives may list Debian or Ubuntu in ID_LIKE.
    if [[ $OSTYPE == linux* && -r /etc/os-release ]] && command -v apt-get &>/dev/null &&
       ( unset ID; source /etc/os-release && [[ $ID == debian || $ID == ubuntu ]] ); then
        _devupdate_step "APT index" --interactive sudo apt-get update &&
            _devupdate_step "APT packages" --interactive sudo apt-get upgrade || result=1
    fi
    if command -v rustup &>/dev/null; then
        _devupdate_step "Rustup and toolchains" rustup update || result=1
    fi
    if command -v uv &>/dev/null; then
        _devupdate_step "uv tools" uv tool upgrade --all || result=1
    fi
    if command -v gh &>/dev/null; then
        _devupdate_step "GitHub CLI extensions" gh extension upgrade --all || result=1
    fi

    if [[ -f "$ZSH/tools/upgrade.sh" ]]; then
        _devupdate_step "Oh My Zsh" zsh -f "$ZSH/tools/upgrade.sh" || result=1
        _devupdate_step "Oh My Zsh plugins" _devupdate_zsh_plugins || result=1
    fi

    if command -v nvim &>/dev/null; then
        _devupdate_step "Neovim plugins" nvim --headless -i NONE '+Lazy! update' '+lua
            local plugins = vim.iter(require("lazy").plugins())
            if vim.v.errmsg ~= "" or plugins:any(require("lazy.core.plugin").has_errors) then
                vim.cmd("cquit")
            end
        ' +qa || result=1
        # Load the updated plugin and wait for asynchronous parser installs.
        _devupdate_step "Treesitter parsers" nvim --headless -i NONE '+lua
            local ok, updated = pcall(function()
                return require("nvim-treesitter").update(nil, { summary = true }):wait(300000)
            end)
            if not ok then print(updated) end
            if not ok or not updated then vim.cmd("cquit") end
        ' +qa || result=1
    fi

    return "$result"
}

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
