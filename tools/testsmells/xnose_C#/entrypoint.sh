#!/bin/sh
set -eu

input_path=${1:-/repo}
if [ "$#" -gt 0 ]; then
    shift
fi

work_dir=$(mktemp -d)
trap 'rm -rf "$work_dir"' EXIT

if [ -f "$input_path" ]; then
    solution_path=$input_path
elif [ -d "$input_path" ]; then
    candidates="$work_dir/candidates"
    find "$input_path" \
        \( -type d \( -name .git -o -name bin -o -name obj -o -name .vs \) -prune \) -o \
        \( -type f \( -iname '*.slnx' -o -iname '*.sln' \) -print \) |
        LC_ALL=C sort > "$candidates"

    if [ -s "$candidates" ]; then
        candidate_count=$(wc -l < "$candidates")

        case "$input_path" in
            /) search_prefix= ;;
            */) search_prefix=${input_path%/} ;;
            *) search_prefix=$input_path ;;
        esac

        shallowest_depth=
        while IFS= read -r candidate; do
            relative_path=${candidate#"$search_prefix"/}
            relative_dir=$(dirname "$relative_path")
            if [ "$relative_dir" = "." ]; then
                candidate_depth=0
            else
                candidate_depth=$(printf '%s\n' "$relative_dir" | awk -F/ '{print NF}')
            fi

            if [ -z "$shallowest_depth" ] || [ "$candidate_depth" -lt "$shallowest_depth" ]; then
                shallowest_depth=$candidate_depth
                solution_path=$candidate
            fi
        done < "$candidates"

        if [ "$candidate_count" -gt 1 ]; then
            echo "Found $candidate_count solution files; selecting the shallowest (first lexicographically on ties): $solution_path" >&2
        fi
    else
        find "$input_path" \
            \( -type d \( -name .git -o -name bin -o -name obj -o -name .vs \) -prune \) -o \
            \( -type f -iname '*.csproj' -print \) |
            LC_ALL=C sort > "$candidates"
        if [ ! -s "$candidates" ]; then
            echo "No .slnx, .sln, or .csproj file found under $input_path." >&2
            exit 2
        fi

        candidate_count=$(wc -l < "$candidates")
        if [ "$candidate_count" -ne 1 ]; then
            echo "Found multiple C# project files and no solution; specify one explicitly:" >&2
            cat "$candidates" >&2
            exit 2
        fi
        IFS= read -r solution_path < "$candidates"
    fi
else
    echo "Input path does not exist: $input_path" >&2
    exit 2
fi

output_dir=${XNose_OUTPUT_DIR:-/out}
mkdir -p "$output_dir"
output_report=$output_dir/xnose-next-report.json
report_path=$(dirname "$solution_path")/xnose-next-report.json

if [ "$report_path" != "$output_report" ]; then
    backup_path=
    if [ -e "$report_path" ] || [ -L "$report_path" ]; then
        backup_path=$work_dir/existing-report
        cp -a "$report_path" "$backup_path"
    fi

    rm -f "$report_path"
    cleanup_report() {
        if [ -L "$report_path" ] && [ "$(readlink "$report_path")" = "$output_report" ]; then
            rm -f "$report_path"
        fi
        if [ -n "$backup_path" ]; then
            mv "$backup_path" "$report_path"
        fi
    }
    trap 'cleanup_report; rm -rf "$work_dir"' EXIT
    ln -s "$output_report" "$report_path"
fi

dotnet run --no-build -c Release \
    --project /app/XNoseNext.Tool/XNoseNext.Tool.csproj -- \
    detect-test-smells -s "$solution_path" "$@"
