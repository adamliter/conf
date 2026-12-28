#!/usr/bin/env bash
set -o nounset
set -o pipefail

input="$(cat)"

# One jq call; fields are |-separated (a non-whitespace delimiter, so empty
# fields are preserved by read). Missing values become empty strings.
IFS='|' read -r model effort cwd pr_num pr_state ctx_pct cost added removed \
    thinking fast cache_warm cache_expires \
    five_pct five_reset week_pct week_reset < <(
    jq -r '
        # A time may be epoch seconds, epoch milliseconds, or an ISO string.
        def epoch:
            if . == null then ""
            elif type == "number" then (if . > 1e12 then . / 1000 else . end | floor)
            else (try (sub("\\.[0-9]+"; "") | fromdateiso8601) catch "")
            end;
        def pct: if . == null then "" else floor end;
        [
            (.model.display_name // "?"),
            (.effort.level // ""),
            (.workspace.current_dir // .cwd // ""),
            (.pr.number // ""),
            (.pr.review_state // ""),
            (.context_window.used_percentage | pct),
            (.cost.total_cost_usd // ""),
            (.cost.total_lines_added // ""),
            (.cost.total_lines_removed // ""),
            (.thinking.enabled | if . == null then "" else tostring end),
            (.fast_mode | if . == null then "" else tostring end),
            (.prompt_cache.warm | if . == null then "" else tostring end),
            (.prompt_cache.expires_at | epoch),
            (.rate_limits.five_hour.used_percentage | pct),
            (.rate_limits.five_hour.resets_at | epoch),
            (.rate_limits.seven_day.used_percentage | pct),
            (.rate_limits.seven_day.resets_at | epoch)
        ] | map(tostring) | join("|")' <<<"${input}"
)

dim=$'\e[2m'
reset=$'\e[0m'
sep="${dim} │ ${reset}"

# Color by percentage: green below 70, yellow below 90, red otherwise.
color() {
    if [ "$1" -ge 90 ]; then
        printf '\e[31m'
    elif [ "$1" -ge 70 ]; then
        printf '\e[33m'
    else
        printf '\e[32m'
    fi
}

# Context bar: ten cells, filled in proportion to the percentage used.
context_bar() {
    local filled=$(($1 / 10)) i bar=""
    for ((i = 0; i < 10; i++)); do
        if [ "${i}" -lt "${filled}" ]; then bar+="▓"; else bar+="░"; fi
    done
    printf '%s' "${bar}"
}

# The time until an epoch, compactly: 2d3h, 4h10m, 25m.
until_time() {
    local s=$(($1 - $(date +%s)))
    if [ "${s}" -le 0 ]; then
        printf 'now'
        return
    fi
    local d=$((s / 86400)) h=$(((s % 86400) / 3600)) m=$(((s % 3600) / 60))
    if [ "${d}" -gt 0 ]; then
        printf '%dd%dh' "${d}" "${h}"
    elif [ "${h}" -gt 0 ]; then
        printf '%dh%dm' "${h}" "${m}"
    else
        printf '%dm' "${m}"
    fi
}

# One usage window: label, percentage used, epoch at which it resets.
usage_window() {
    local out
    out="$1 $(color "$2")$2%${reset}"
    if [ -n "$3" ]; then
        out+="${dim} ($(until_time "$3"))${reset}"
    fi
    printf '%s' "${out}"
}

# Where we are: the repository, the directory inside it, and the branch. The
# repository is named after git's common directory, which is right in a bare
# checkout (<repo>/.bare with worktrees beside it) and in an ordinary clone.
loc=""
branch=""
[ -n "${cwd}" ] || cwd="${PWD}"
if git -C "${cwd}" rev-parse --git-dir >/dev/null 2>&1; then
    common="$(git -C "${cwd}" rev-parse --path-format=absolute --git-common-dir 2>/dev/null)"
    case "$(basename "${common}")" in
        .bare | .git) repo="$(basename "$(dirname "${common}")")" ;;
        *.git) repo="$(basename "${common}" .git)" ;;
        *) repo="$(basename "${common}")" ;;
    esac
    top="$(git -C "${cwd}" rev-parse --show-toplevel 2>/dev/null)"
    if [ -z "${top}" ]; then
        loc="${repo}${dim} (bare)${reset}"
    else
        loc="${repo}"
        if [ "${cwd}" != "${top}" ] && [ "${cwd#"${top}"/}" != "${cwd}" ]; then
            loc+="${dim}/${cwd#"${top}"/}${reset}"
        fi
        branch="$(git -C "${cwd}" symbolic-ref --short -q HEAD 2>/dev/null)"
        [ -n "${branch}" ] || branch="$(git -C "${cwd}" rev-parse --short HEAD 2>/dev/null)"
        if [ -n "${branch}" ] \
            && [ -n "$(git -C "${cwd}" --no-optional-locks status --porcelain 2>/dev/null | head -n 1)" ]; then
            branch+="*"
        fi
    fi
else
    loc="${cwd/#"${HOME}"/\~}"
fi

# Line 1: model, repository, branch, pull request.
line1="\e[1m${model}${reset}"
[ -n "${effort}" ] && line1+="${dim} ${effort}${reset}"
[ "${fast}" = "true" ] && line1+=" \e[35m⚡fast${reset}"
[ "${thinking}" = "true" ] && line1+="${dim} thinking${reset}"
[ -n "${loc}" ] && line1+="${sep}${loc}"
[ -n "${branch}" ] && line1+=" \e[36m${branch}${reset}"
[ -n "${pr_num}" ] && line1+="${sep}PR #${pr_num}${dim} ${pr_state}${reset}"

# Line 2: context, prompt cache, usage windows, session cost, lines changed.
parts=()
if [ -n "${ctx_pct}" ]; then
    parts+=("ctx $(color "${ctx_pct}")$(context_bar "${ctx_pct}") ${ctx_pct}%${reset}")
fi
# Prompt cache: the time it expires if warm, "cold" if it was used and expired.
if [ "${cache_warm}" = "true" ] && [ -n "${cache_expires}" ]; then
    parts+=("cache ${dim}until $(date -r "${cache_expires}" +%H:%M)${reset}")
elif [ "${cache_warm}" = "false" ]; then
    parts+=("cache \e[33mcold${reset}")
fi
[ -n "${five_pct}" ] && parts+=("$(usage_window 5h "${five_pct}" "${five_reset}")")
[ -n "${week_pct}" ] && parts+=("$(usage_window 7d "${week_pct}" "${week_reset}")")
if [ -n "${cost}" ]; then
    parts+=("session $(printf '$%.2f' "${cost}")")
fi
if [ -n "${added}${removed}" ]; then
    parts+=("\e[32m+${added:-0}${reset} \e[31m-${removed:-0}${reset}")
fi

printf '%b\n' "${line1}"
if [ "${#parts[@]}" -gt 0 ]; then
    out=""
    for part in "${parts[@]}"; do
        [ -n "${out}" ] && out+="${sep}"
        out+="${part}"
    done
    printf '%b\n' "${out}"
fi
