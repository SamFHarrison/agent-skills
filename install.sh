#!/bin/sh
set -eu

usage() {
    cat <<'EOF'
Usage: ./install.sh --agent <codex|claude|kiro> [--target-dir <directory>]
       ./install.sh --target-dir <directory>

Symlink each skill from this checkout into an agent's skills directory.
EOF
}

fail() {
    printf '%s\n' "$1" >&2
    exit 1
}

agent=
target_dir=
while [ "$#" -gt 0 ]; do
    case "$1" in
        --agent|--target-dir)
            case "${2-}" in
                ''|--*) fail "Missing value for $1. See --help." ;;
            esac
            case "$1" in
                --agent) agent=$2 ;;
                --target-dir) target_dir=$2 ;;
            esac
            shift 2
            ;;
        -h|--help) usage; exit 0 ;;
        *) fail "Unknown argument: $1. See --help." ;;
    esac
done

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

repo_dir=$(CDPATH= cd -P -- "$(dirname -- "$0")" && pwd -P)
found=0
status=0
for skill_dir in "$repo_dir"/skills/*; do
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
