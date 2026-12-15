#!/bin/sh
set -eu

usage() {
    cat <<'EOF'
Usage: ./install.sh --agent <codex|claude|kiro> [--target-dir <directory>] [--skill <name>...]
       ./install.sh --target-dir <directory> [--skill <name>...]
       ./install.sh --list

Symlink skills from this checkout into an agent's skills directory.
Use --list to see available names. Pass one or more names after --skill.
Omit --skill to install all skills.
EOF
}

fail() {
    printf '%s\n' "$1" >&2
    exit 1
}

repo_dir=$(CDPATH= cd -P -- "$(dirname -- "$0")" && pwd -P)
agent=
target_dir=
list=0
# Save selected names after the arguments still being parsed.
remaining=$#
while [ "$remaining" -gt 0 ]; do
    case "$1" in
        --agent|--target-dir)
            [ "$remaining" -ge 2 ] || fail "Missing value for $1. See --help."
            case "${2-}" in
                ''|--*) fail "Missing value for $1. See --help." ;;
            esac
            case "$1" in
                --agent) agent=$2 ;;
                --target-dir) target_dir=$2 ;;
            esac
            shift 2
            remaining=$((remaining - 2))
            ;;
        --skill)
            [ "$remaining" -ge 2 ] || fail 'Missing value for --skill. See --help.'
            case "$2" in
                ''|--*|-h) fail 'Missing value for --skill. See --help.' ;;
            esac
            shift
            remaining=$((remaining - 1))
            while [ "$remaining" -gt 0 ]; do
                case "$1" in
                    --*|-h) break ;;
                    ''|.*|*/*) fail "Unknown skill: $1. See --list." ;;
                esac
                skill_dir=$repo_dir/skills/$1
                [ -f "$skill_dir/SKILL.md" ] || fail "Unknown skill: $1. See --list."
                set -- "$@" "$skill_dir"
                shift
                remaining=$((remaining - 1))
            done
            ;;
        --list) list=1; shift; remaining=$((remaining - 1)) ;;
        -h|--help) usage; exit 0 ;;
        *) fail "Unknown argument: $1. See --help." ;;
    esac
done

if [ "$list" -eq 1 ]; then
    for skill_dir in "$repo_dir"/skills/*; do
        [ -f "$skill_dir/SKILL.md" ] || continue
        printf '%s\n' "${skill_dir##*/}"
    done
    exit 0
fi

case "$agent" in
    codex) default_dir=.agents/skills ;;
    claude) default_dir=.claude/skills ;;
    kiro) default_dir=.kiro/skills ;;
    '') [ -n "$target_dir" ] || fail 'Specify --agent or --target-dir. See --help.' ;;
    *) fail "Unknown agent: $agent. Choose codex, claude, or kiro." ;;
esac

if [ -z "$target_dir" ]; then
    [ -n "${HOME-}" ] || fail 'Set HOME or pass --target-dir.'
    target_dir=$HOME/$default_dir
fi
case "$target_dir" in
    /*) ;;
    *) target_dir=$PWD/$target_dir ;;
esac

if [ "$#" -eq 0 ]; then
    set -- "$repo_dir"/skills/*
fi

found=0
status=0
for skill_dir do
    [ -f "$skill_dir/SKILL.md" ] || continue
    if [ "$found" -eq 0 ]; then
        mkdir -p "$target_dir"
        found=1
    fi

    link=$target_dir/${skill_dir##*/}
    if [ -L "$link" ] && [ "$(readlink "$link")" = "$skill_dir" ]; then
        printf 'Already linked %s\n' "$link"
    elif [ -e "$link" ] || [ -L "$link" ]; then
        printf 'Conflict at %s. Existing entry kept.\n' "$link" >&2
        status=1
    elif ln -sn "$skill_dir" "$link"; then
        printf 'Linked %s\n' "$link"
    else
        status=1
    fi
done

if [ "$found" -eq 0 ]; then
    printf 'No skills found. Add a folder with a SKILL.md under %s/skills.\n' "$repo_dir"
fi
exit "$status"
