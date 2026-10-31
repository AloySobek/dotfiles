case $- in *i*) ;; *) return ;; esac

if [[ -r /usr/share/bash-completion/bash_completion ]]; then
    source /usr/share/bash-completion/bash_completion
elif [[ -r /etc/bash_completion ]]; then
    source /etc/bash_completion
fi

HISTFILE="$HOME/.bash_history"
HISTSIZE=65536
HISTFILESIZE=65536
HISTCONTROL=erasedups
HISTTIMEFORMAT='%F %T '
shopt -s histappend

bind '"\C-p": history-search-backward'
bind '"\C-n": history-search-forward'
bind '"\e[A": history-search-backward'
bind '"\e[B": history-search-forward'
bind '"\eOA": history-search-backward'
bind '"\eOB": history-search-forward'
bind '"\t": menu-complete'
bind '"\e[Z": menu-complete-backward'
bind 'set show-all-if-ambiguous off'
bind 'set show-all-if-unmodified off'

__smart_path_complete() {
    local cur dir base prefix entry name candidate only_dirs=0
    local -a pd=() pf=() sd=() sf=()
    [[ ${1-} == -d ]] && only_dirs=1
    cur=${COMP_WORDS[COMP_CWORD]}
    [[ -n $cur ]] || return 1

    if [[ $cur == */* ]]; then
        dir=${cur%/*}
        base=${cur##*/}
        prefix="$dir/"
        [[ -n $dir ]] || dir=/
    else
        dir=.
        base=$cur
        prefix=
    fi

    [[ -d $dir ]] || return 1
    for entry in "$dir"/* "$dir"/.[!.]* "$dir"/..?*; do
        [[ -e $entry || -L $entry ]] || continue
        name=${entry##*/}
        [[ $name == *"$base"* ]] || continue
        ((only_dirs)) && [[ ! -d $entry ]] && continue
        candidate="$prefix$name"

        if [[ -d $entry ]]; then
            candidate+=/
            if [[ $name == "$base"* ]]; then
                pd+=("$candidate")
            else
                sd+=("$candidate")
            fi
        elif [[ $name == "$base"* ]]; then
            pf+=("$candidate")
        else
            sf+=("$candidate")
        fi
    done

    COMPREPLY=("${pd[@]}" "${pf[@]}" "${sd[@]}" "${sf[@]}")
    ((${#COMPREPLY[@]}))
}

__smart_dir_complete() { __smart_path_complete -d; }

complete -o nosort -o filenames -o bashdefault -o default -F __smart_path_complete -D
complete -o nosort -o filenames -o bashdefault -o default -F __smart_path_complete -E
complete -o nosort -o filenames -o bashdefault -o default -F __smart_path_complete -I
complete -o nosort -o filenames -o bashdefault -o default -F __smart_dir_complete cd

alias ls='ls --color=auto'
alias ll='ls -al'

__bash_git_prompt() {
    local branch
    branch=$(git symbolic-ref -q --short HEAD 2>/dev/null ||
             git rev-parse --short HEAD 2>/dev/null) || return
    printf '[%s] ' "$branch"
}

__bash_prompt_command() {
    history -a
    PS1="\[\e[33m\]\w\[\e[0m\] \[\e[36m\]$(__bash_git_prompt)\[\e[0m\]\$ "
}
PROMPT_COMMAND=__bash_prompt_command

export NVM_DIR="$HOME/.nvm"
[[ -s $NVM_DIR/nvm.sh ]] && source "$NVM_DIR/nvm.sh"
[[ -s $NVM_DIR/bash_completion ]] && source "$NVM_DIR/bash_completion"

export PNPM_HOME="$HOME/.local/share/pnpm"
case ":$PATH:" in *":$PNPM_HOME/bin:"*) ;; *) export PATH="$PNPM_HOME/bin:$PATH" ;; esac

[[ -f $HOME/yandex-cloud/path.bash.inc ]] && source "$HOME/yandex-cloud/path.bash.inc"
[[ -f $HOME/yandex-cloud/completion.bash.inc ]] && source "$HOME/yandex-cloud/completion.bash.inc"
[[ -f $HOME/vk-cloud-solutions/path.bash.inc ]] && source "$HOME/vk-cloud-solutions/path.bash.inc"
