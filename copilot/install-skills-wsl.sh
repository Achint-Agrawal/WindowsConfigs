#!/usr/bin/env bash
set -euo pipefail

script_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)"
source_dir="$script_dir/skills"
names_dir=""
target_dir="$HOME/.copilot/skills"

while (($#)); do
    case "$1" in
        --source|--names-from|--target)
            if (($# < 2)) || [[ -z "$2" ]]; then
                printf 'Missing value for %s\n' "$1" >&2
                exit 2
            fi
            case "$1" in
                --source) source_dir="$2" ;;
                --names-from) names_dir="$2" ;;
                --target) target_dir="$2" ;;
            esac
            shift 2
            ;;
        *)
            printf 'Unknown argument: %s\n' "$1" >&2
            exit 2
            ;;
    esac
done

if [[ -z "$names_dir" ]]; then
    names_dir="$source_dir"
fi
if [[ ! -d "$source_dir" || ! -d "$names_dir" ]]; then
    printf 'Skill source or name directory does not exist: %s, %s\n' "$source_dir" "$names_dir" >&2
    exit 1
fi

source_dir="$(cd -- "$source_dir" && pwd -P)"
names_dir="$(cd -- "$names_dir" && pwd -P)"
mkdir -p -- "$target_dir"
target_dir="$(cd -- "$target_dir" && pwd -P)"
status=0

shopt -s nullglob
for entry in "$names_dir"/*; do
    [[ -d "$entry" && -f "$entry/SKILL.md" ]] || continue
    name="${entry##*/}"
    source="$source_dir/$name"
    target="$target_dir/$name"
    if [[ ! -f "$source/SKILL.md" ]]; then
        printf 'Skill is missing from the source: %s\n' "$source" >&2
        status=1
        continue
    fi
    if [[ -L "$target" ]]; then
        if [[ "$(readlink -- "$target")" == "$source" ]]; then
            continue
        fi
        printf 'Refusing to replace a different skill link: %s\n' "$target" >&2
        status=1
    elif [[ -e "$target" ]]; then
        printf 'Refusing to replace an existing skill path: %s\n' "$target" >&2
        status=1
    else
        ln -s -- "$source" "$target"
    fi
done

exit "$status"
