#
# Bash port of prompt.zsh.
# Colours are wrapped in \001 and \002 so bash does not count them toward the prompt's width.
#

__prompt_color() {
    printf '\001\033[%sm\002' "$1"
}

COLOR_DEFAULT=$(__prompt_color 39)

COLOR_DIRECTORY=$(__prompt_color '38;5;197')

COLOR_GIT=$(__prompt_color '38;5;39')
COLOR_MODIFIED=$(__prompt_color '38;5;36')
COLOR_AHEAD=$(__prompt_color '38;5;46')
COLOR_BEHIND=$(__prompt_color '38;5;226')
COLOR_NO_UPSTREAM=$(__prompt_color '38;5;196')

get_git_branch() {
    git branch --show-current 2>/dev/null
}

get_uncommitted_file_count() {
    git status --short 2> /dev/null | wc -l | tr -d ' '
}

get_upstream() {
    git rev-parse --abbrev-ref --symbolic-full-name @{u} 2>/dev/null
}

get_ahead_behind_counts() {
    git rev-list --count --left-right HEAD...$(get_upstream) 2>/dev/null
}

format_git_prompt() {
    local BRANCH OUTPUT UNCOMMITED_FILE_COUNT UPSTREAM AHEAD_BEHIND_COUNTS AHEAD BEHIND

    BRANCH=$(get_git_branch)
    if [[ "${BRANCH}" = "" ]]
    then
        return
    fi

    OUTPUT="${BRANCH}"

    UNCOMMITED_FILE_COUNT=$(get_uncommitted_file_count)

    if [[ "${UNCOMMITED_FILE_COUNT}" != "0" ]]
    then
        OUTPUT="${OUTPUT} ${COLOR_MODIFIED}~${UNCOMMITED_FILE_COUNT}${COLOR_GIT}"
    fi

    UPSTREAM=$(get_upstream)

    if [[ "${UPSTREAM}" = "" ]]
    then
        OUTPUT="${OUTPUT} ${COLOR_NO_UPSTREAM}x${COLOR_GIT}"
    else
        AHEAD_BEHIND_COUNTS=$(get_ahead_behind_counts)
        AHEAD=$(echo ${AHEAD_BEHIND_COUNTS} | awk '{print $1}')
        if [[ "${AHEAD}" != "0" ]]
        then
            OUTPUT="${OUTPUT} ${COLOR_AHEAD}↑${AHEAD}${COLOR_GIT}"
        fi

        BEHIND=$(echo ${AHEAD_BEHIND_COUNTS} | awk '{print $2}')
        if [[ "${BEHIND}" != "0" ]]
        then
            OUTPUT="${OUTPUT} ${COLOR_BEHIND}↓${BEHIND}${COLOR_GIT}"
        fi
    fi

    echo "${COLOR_GIT}[${OUTPUT}]${COLOR_DEFAULT}"
}

PS1='${COLOR_DIRECTORY}${PWD}${COLOR_DEFAULT} $(format_git_prompt)\$ '
