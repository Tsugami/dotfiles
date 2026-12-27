if status is-interactive
    abbr -a g git
    abbr -a gp git push origin HEAD
    abbr -a glrm git pull origin main --rebase
    abbr -a ghpr gh pr create -f
    abbr -a ghprd gh pr create -f -d
end
