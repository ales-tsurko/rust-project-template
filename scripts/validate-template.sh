#!/usr/bin/env bash
set -euo pipefail

mode=${1:-platform}
case "$mode" in
    platform|quality) ;;
    *) printf 'Usage: bash scripts/validate-template.sh [platform|quality]\n' >&2; exit 2 ;;
esac

template_root=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
scratch=$(mktemp -d)
trap 'rm -rf "$scratch"' EXIT

for kind in bin lib; do
    project="template-smoke-$kind"
    cargo generate --path "$template_root" --name "$project" \
        --destination "$scratch" --"$kind" --silent
    (
        cd "$scratch/$project"
        test ! -e cargo-generate.toml
        test ! -e scripts/validate-template.sh
        test ! -e scripts/install-tools.sh
        test ! -e .github/workflows/template.yml
        test -f .github/workflows/ci.yml
        test ! -e .github/workflows/ci.yml.liquid
        test -f justfile
        test ! -e Makefile
        cmp justfile "$template_root/justfile"
        cmp STYLE.md "$template_root/STYLE.md"
        if grep -R -n -E '\{\{(project-name|crate_name)\}\}|\{% (raw|endraw) %\}' Cargo.toml README.md src .github; then
            printf 'Unexpanded template markers remain in %s\n' "$project" >&2
            exit 1
        fi
        test -f src/lib.rs
        if [ "$kind" = lib ]; then
            test ! -e src/main.rs
        fi
        case "$mode" in
            platform)
                just build _ci
                just test --lib -E 'test(preserves_unicode)'
                just test --doc
                if [ "$kind" = bin ]; then
                    output=$(just run)
                    test "$output" = 'Hello, Rust!'
                fi
                ;;
            quality) just code-health ;;
        esac
    )
done
