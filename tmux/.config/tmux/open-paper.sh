#!/bin/bash
# Bound to leader P, run inside a popup: pick a paper note in the Work vault
# (Papers/*.md with an `overleaf:` address) and edit the paper live in nvim
# through overleaf.nvim, in a tmux session "paper-<Title>". If that session
# already exists, this only switches to it. nvim connects straight to the
# project (paper_notes.connect_to), with no project picker.
#
# A paper gets an `overleaf:` address when you link it (`gtd.py paper link`,
# or the prompt that comes up when you connect to an unlinked project).

vault=${NOTES_VAULT:-$HOME/Documents/Obsidian/Work}
papers=$vault/Papers

# One line per paper: title <TAB> status <TAB> project id. The fields come
# from the note's frontmatter, the block between the first two --- lines.
list=$(for f in "$papers"/*.md; do
    [[ ${f##*/} == Pipeline.md ]] && continue
    awk -v name="$(basename "$f" .md)" '
        NR == 1 && $0 != "---" { exit }
        NR > 1 && $0 == "---" { exit }
        /^status:/ { s = $0; sub(/^status:[ \t]*/, "", s); gsub(/"/, "", s) }
        /^overleaf:/ && match($0, /\/project\/[0-9a-f]+/) { id = substr($0, RSTART + 9, RLENGTH - 9) }
        END { if (id != "") printf "%s\t%s\t%s\n", name, s, id }
    ' "$f"
done)

if [[ -z $list ]]; then
    echo "No paper note in $papers has an overleaf: address."
    sleep 2
    exit 0
fi

pick=$(printf '%s\n' "$list" | fzf --delimiter='\t' --with-nth=1,2 --tabstop=4 \
    --prompt="Overleaf paper: " --reverse) || exit 0
IFS=$'\t' read -r title _ id <<<"$pick"
[[ -n $id ]] || exit 0

# Session names can't have . or :, so keep letters, digits, _ and -, with
# spaces as _, and at most 40 characters.
name=${title// /_}
name=${name//[^A-Za-z0-9_-]/}
session=paper-${name:0:40}

if ! tmux has-session -t "=$session" 2>/dev/null; then
    tmux new-session -d -s "$session" -c "$papers"
    # Started through the shell, so the session stays when nvim quits.
    tmux send-keys -t "=$session:" "nvim -c 'lua require(\"paper_notes\").connect_to(\"$id\")'" Enter
fi
tmux switch-client -t "=$session"
