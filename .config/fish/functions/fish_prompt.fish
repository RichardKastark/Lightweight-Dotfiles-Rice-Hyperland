# Minimalist and dynamic native Fish prompt
# Integrates 100% with Matugen by using the terminal's ANSI palette.

function fish_prompt
    # Save the exit status of the last executed command
    set -l last_status $status

    # Define dynamic colors mapped to your Matugen palette in Foot
    # (The names correspond to the colors defined in colors.ini)
    set -l normal (set_color normal)
    set -l dir_color (set_color cyan)       # Color for the path (Matugen Cyan)
    set -l git_color (set_color magenta)    # Color for the Git branch (Matugen Magenta)
    set -l success_arrow (set_color blue)   # Arrow if command was successful (Matugen Blue)
    set -l error_arrow (set_color red)      # Red arrow in case of error (Matugen Red)

    # 1. Show the current path in a compact form (e.g. ~/S/Arch)
    echo -n -s $dir_color (prompt_pwd) $normal ' '

    # 2. If it is a Git repository, show the active branch
    if type -q git
        set -l git_branch (git symbolic-ref --short HEAD 2>/dev/null)
        if test -n "$git_branch"
            echo -n -s $normal '(' $git_color $git_branch $normal ') '
        end
    end

    # 3. Show the prompt indicator (❯) reactive to errors
    if test $last_status -eq 0
        echo -n -s $success_arrow '❯ ' $normal
    else
        echo -n -s $error_arrow '❯ ' $normal
    end
end
