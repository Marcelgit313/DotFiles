# Copper Dusk: warm accents and quiet terminal essentials.
set -g fish_color_normal e5dec9
set -g fish_color_command e99b54
set -g fish_color_keyword e99b54
set -g fish_color_quote 9cb793
set -g fish_color_param e5dec9
set -g fish_color_redirection e2aa82
set -g fish_color_end cb9168
set -g fish_color_error db8177
set -g fish_color_comment 8f8177
set -g fish_color_autosuggestion 8f8177
set -g fish_color_operator cb9168
set -g fish_color_escape e2aa82
set -g fish_color_valid_path --underline
set -g fish_color_search_match --background=36312f e99b54
set -g fish_color_selection --background=cb9168 242120
set -g fish_pager_color_prefix e99b54 --bold
set -g fish_pager_color_completion e5dec9
set -g fish_pager_color_description b9ad9f
set -g fish_pager_color_progress cb9168
set -g fish_pager_color_selected_background --background=36312f

# Keep Git status compact; avoid scanning untracked files on every prompt.
set -g __fish_git_prompt_showdirtystate 1
set -g __fish_git_prompt_showuntrackedfiles 0
set -g __fish_git_prompt_showupstream auto
set -g __fish_git_prompt_showcolorhints 0
set -g __fish_git_prompt_color b9ad9f
set -g __fish_git_prompt_char_dirtystate '*'
set -g __fish_git_prompt_char_stagedstate '+'

# A clean startup without the distribution's Fastfetch banner.
function fish_greeting
end

# Keep all context on the left, with a familiar shell prompt below it.
function fish_right_prompt
end

function fish_prompt
    set -l last_status $status
    set -l duration $CMD_DURATION
    set -l normal (set_color normal)
    set -l muted (set_color b9ad9f)
    set -l accent (set_color e99b54)
    set -l danger (set_color db8177)
    set -l prompt_symbol '$'

    if test (id -u) -eq 0
        set prompt_symbol '#'
        printf '%s%s@%s ' $danger (whoami) (prompt_hostname)
    else if set -q SSH_CONNECTION; or set -q SSH_TTY
        printf '%s%s@%s ' $muted (whoami) (prompt_hostname)
    end

    printf '%s%s%s' $accent (prompt_pwd --dir-length=1 --full-length-dirs=2) $normal
    fish_git_prompt ' [%s]'

    if set -q VIRTUAL_ENV; and test -n "$VIRTUAL_ENV"
        printf ' %s(%s)' $muted (path basename -- "$VIRTUAL_ENV")
    end
    if test -n "$duration"; and test "$duration" -ge 3000
        printf ' %s%ss' $muted (math --scale=1 "$duration / 1000")
    end
    if test $last_status -ne 0
        printf ' %sexit:%s' $danger $last_status
    end

    printf '\n%s%s%s ' $accent $prompt_symbol $normal
end
