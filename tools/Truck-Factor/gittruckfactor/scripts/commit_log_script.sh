#!/bin/bash

set -e

path=$1
script_dir=$(cd "$(dirname "$0")" && pwd)

if [ -z "$path" ] || ! git -c safe.directory="$path" -C "$path" rev-parse --git-dir >/dev/null 2>&1; then
	echo "ERROR: '$path' is not a Git repository. Pass a valid repository path." >&2
	exit 1
fi

now=$(date)
echo -e "$now: BEGIN git log extraction: $path\n"

rm -f "$path/commitinfo.log" "$path/commitfileinfo.log" "$path/filelist.log" "$path/log.log"

git -c safe.directory="$path" -C "$path" -c diff.renameLimit=999999 log \
	--pretty=format:"%H-;-%aN-;-%aE-;-%at-;-%cN-;-%cE-;-%ct-;-%f" \
	> "$path/commitinfo.log"

git -c safe.directory="$path" -C "$path" -c diff.renameLimit=999999 log \
	--name-status --pretty=format:"commit	%H" --find-renames \
	> "$path/log.log"
awk -F$'\t' -f "$script_dir/log.awk" "$path/log.log" > "$path/commitfileinfo.log"

git -c safe.directory="$path" -C "$path" ls-files > "$path/filelist.log"
rm "$path/log.log"

now=$(date)
echo -e "Log files (commitinfo.log, commitfileinfo.log and filelist.log) were generated in $path folder:\n"
echo -e "$now: END git log extraction: $path\n"
