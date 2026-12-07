#!/bin/bash
# Bound to leader ?, run inside a popup: search the key bindings. Esc closes.
# Lists the bindings with a "Group: description" note in tmux.conf, which leaves
# out tmux's own defaults, then the keys that have no such note to read.

{
    {
        tmux list-keys -N -T prefix -P 'leader '
        tmux list-keys -N -T root -P ''
    } | sed -nE 's/^(leader )? *([^ ]+) +([A-Z][a-z]+): (.*)$/\3\t\1\2\t\4/p' |
        sort -s -t$'\t' -k1,1
    # Bound by plugins, or too repetitive to list one by one.
    printf '%s\t%s\t%s\n' \
        Pane 'C-h/j/k/l' 'move between panes and nvim splits' \
        Pane 'M-h/j/k/l' 'resize' \
        Pane 'leader z' 'zoom' \
        Pane 'leader F' 'copy a path, hash or URL by hint' \
        Window 'leader 1-9' 'select by number' \
        Window 'leader ,' 'rename' \
        Session 'leader d' 'detach' \
        Session 'leader W' 'save all sessions' \
        Session 'leader R' 'restore all sessions' \
        Other 'leader I' 'install plugins' \
        Other 'leader U' 'update plugins'
} | sort -s -t$'\t' -k1,1 |
    awk -F'\t' '{ printf "%-9s %-12s %s\n", $1, $2, $3 }' |
    fzf --reverse --no-sort --prompt='Keys> ' >/dev/null
exit 0
