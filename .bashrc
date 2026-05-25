case $- in
    *i*) ;;
    *) return ;;
esac

if [ -r /usr/share/bash-completion/bash_completion ]; then
    . /usr/share/bash-completion/bash_completion
elif [ -r /etc/bash_completion ]; then
    . /etc/bash_completion
fi

HISTFILE="$HOME/.bash_history"
HISTSIZE=65536
HISTFILESIZE=65536

shopt -s histappend
HISTCONTROL=erasedups

HISTTIMEFORMAT='%F %T '

bind '"\e[A": history-search-backward'
bind '"\e[B": history-search-forward'

alias ls='ls --color=auto'
alias ll='ls -al'

__bash_git_prompt() {
    git rev-parse --is-inside-work-tree >/dev/null 2>&1 || return

    local branch color
    branch=$(git symbolic-ref --quiet --short HEAD 2>/dev/null ||
        git rev-parse --short HEAD 2>/dev/null) || return

    if git diff --quiet HEAD -- 2>/dev/null; then
        color='\[\e[32m\]'
    else
        color='\[\e[31m\]'
    fi

    printf '%s%s\[\e[0m\] ' "$color" "$branch"
}

__bash_prompt_command() {
    history -a
    history -n

    PS1="\[\e[33m\]\w\[\e[0m\] $(__bash_git_prompt)\$ "
}

PROMPT_COMMAND=__bash_prompt_command
