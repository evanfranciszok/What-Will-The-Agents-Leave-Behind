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
    find_candidates() {
        search_root=$1
        depth=$2
        if [ "$depth" = "root" ]; then
            find "$search_root" -maxdepth 1 -type f \
                \( -iname '*.slnx' -o -iname '*.sln' \) -print | LC_ALL=C sort
        else
            find "$search_root" \
                \( -type d \( -name .git -o -name bin -o -name obj -o -name .vs \) -prune \) -o \
                \( -type f \( -iname '*.slnx' -o -iname '*.sln' \) -print \) |
                LC_ALL=C sort
        fi
    }

    candidates="$work_dir/candidates"
    find_candidates "$input_path" root > "$candidates"
    if [ ! -s "$candidates" ]; then
        find_candidates "$input_path" recursive > "$candidates"
    fi

    if [ -s "$candidates" ]; then
        candidate_count=$(wc -l < "$candidates")
        if [ "$candidate_count" -ne 1 ]; then
            echo "Found multiple solution files; specify one explicitly:" >&2
            cat "$candidates" >&2
            exit 2
        fi
        IFS= read -r solution_path < "$candidates"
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
