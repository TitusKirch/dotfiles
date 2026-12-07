alias fm='forgemap'
alias fcd='forgemap cd'
alias a='php artisan'
alias nrd='nr dev'
alias c.='code .'

# Only in a real terminal: without one, eza waits for file names on stdin, and
# coding agents that inherit the alias would hang. `ls` and `cat` stay the
# originals for the same reason, agents expect their standard flags.
if [[ -t 0 ]] && (( $+commands[eza] )); then
  alias ll='eza -l --git'
  alias la='eza -la --git'
  alias lt='eza --tree --level=2 --git-ignore'
fi

export BAT_THEME='Dracula'
export FZF_DEFAULT_OPTS='--height=40% --layout=reverse --color=fg:#f8f8f2,bg+:#44475a,fg+:#f8f8f2,hl:#50fa7b,hl+:#50fa7b,info:#6272a4,prompt:#ff79c6,pointer:#ff79c6,marker:#ffb86c'
