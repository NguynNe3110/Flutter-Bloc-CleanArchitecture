#!/bin/sh
set -eu
task_tools_dir=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
task_flavor=$1
shift
task_env_path="$task_tools_dir/../env/$task_flavor.env"
if [ ! -f "$task_env_path" ]; then
    echo "Missing $task_env_path. Run make gen_env from the repository root." >&2
    exit 1
fi
cd "$task_tools_dir/../app"
exec flutter "$@" -t lib/main.dart --flavor "$task_flavor" --dart-define-from-file="$task_env_path"
