#!/bin/bash
set -euo pipefail

REPO_COUNT=10
TOOLS_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
SCAN_DIR="$TOOLS_DIR/../results/top-scan"
TOTAL_WEIGHTED_MS=0

mapfile -t JSON_FILES < <(find "$SCAN_DIR" -maxdepth 1 -type f -name '*.json' -print)
if (( REPO_COUNT > ${#JSON_FILES[@]} )); then
    echo "Requested $REPO_COUNT repos, but found only ${#JSON_FILES[@]} JSON files in $SCAN_DIR." >&2
    exit 1
fi
mapfile -t JSON_FILES < <(printf '%s\n' "${JSON_FILES[@]}" | shuf -n "$REPO_COUNT")

for JSON_FILE in "${JSON_FILES[@]}"; do
    REPO="$(jq -er '.repo | strings | select(length > 0)' "$JSON_FILE")"
    AI_COMMITS="$(jq -er '.ai_commits_count | numbers | select(. >= 0) | floor' "$JSON_FILE")"
    if [[ ! "$REPO" =~ ^[[:alnum:]._-]+/[[:alnum:]._-]+$ ]]; then
        echo "Invalid repository name in $JSON_FILE: $REPO" >&2
        exit 1
    fi

    REPO_NAME="${REPO//\//_}"
    PROJ="/tmp/$REPO_NAME"
    OUT="$TOOLS_DIR/testout/$REPO_NAME"
    if [[ -e "$PROJ" ]]; then
        echo "Repository path already exists: $PROJ" >&2
        exit 1
    fi
    mkdir -p "$OUT"

    START_MS="$(date +%s%3N)"
    echo "Cloning $REPO into $PROJ"
    git clone --quiet "https://github.com/$REPO.git" "$PROJ"
    echo "Analyzing: $PROJ"

    echo running scc
    SCC_OUTPUT="$(docker run --rm --cpus=4 \
        -v "$PROJ:/pwd:ro" \
        tool-scc scc --format json /pwd)"
    printf '%s\n' "$SCC_OUTPUT" > "$OUT/scc_out.scc"
    SCC_LANGUAGES="$(jq -er '
        def code($name): ([.[] | select(.Name == $name) | .Code] | add // 0);
        code("Java") as $java
        | code("C#") as $csharp
        | if $java == 0 and $csharp == 0 then error("scc found neither Java nor C#")
          else
            [if $java >= $csharp then "java" else "csharp" end, ($java | tostring), ($csharp | tostring)]
            | @tsv
          end
    ' <<< "$SCC_OUTPUT")"
    read -r LANGUAGE JAVA_CODE CSHARP_CODE <<< "$SCC_LANGUAGES"
    printf 'scc: Java %s code lines, C# %s code lines; using %s detector\n' \
        "$JAVA_CODE" "$CSHARP_CODE" "$LANGUAGE"

    echo running lag calc graphing
    docker run --rm --cpus=4 \
        -v "$PROJ:/data" \
        -v "$OUT:/out" \
        tool-lag:latest \
        create-dependency-graph \
        --projects-dir=/data \
        --output-path=/out
        echo running lag calc
    docker run --rm --cpus=4 \
        -v "$OUT:/out" \
        tool-lag:latest \
        calculate-technical-lag \
        --dependency-graph-dirs=/out \
        --output-path=/out

    echo running Truckfactor
    PROJ="$PROJ" OUT="$OUT" docker compose -f "$TOOLS_DIR/Truck-Factor/compose.yml" run --rm commit_info
    PROJ="$PROJ" OUT="$OUT" docker compose -f "$TOOLS_DIR/Truck-Factor/compose.yml" run --rm execute

    if [[ "$LANGUAGE" == "java" ]]; then
        echo running tsdetector
        docker run --rm --cpus=4 \
            -v "$PROJ:/project" \
            -v "$OUT:/out" \
            test-smell-detector \
            -g numerical \
            -p /project \
            -o /out/test-smells.csv
    else
        echo running xnose
        docker run --rm --cpus=4 \
            -v "$PROJ:/repo" \
            -v "$OUT:/out" \
            tool-xnose
    fi

    DURATION_MS=$(( $(date +%s%3N) - START_MS ))
    WEIGHTED_MS=$(( DURATION_MS * AI_COMMITS * 2 ))
    TOTAL_WEIGHTED_MS=$(( TOTAL_WEIGHTED_MS + WEIGHTED_MS ))
    printf '%s: %s analysis took %d ms; multiplied by 2 x  %d AI commits = %d ms\n' \
        "$REPO" "$LANGUAGE" "$DURATION_MS" "$AI_COMMITS" "$WEIGHTED_MS"
done

awk -v ms="$TOTAL_WEIGHTED_MS" \
    'BEGIN { printf "Total weighted analysis time: %.3f seconds (%.2f hours)\n", ms / 1000, ms / 3600000 }'
