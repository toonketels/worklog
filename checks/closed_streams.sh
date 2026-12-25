#!/bin/sh
# Runs a built worklog with standard streams closed. A file that is opened then can get the number of a
# stream, and what the program prints would end up in the database.
# Usage: checks/closed_streams.sh ./worklog
# Needs sqlite3. Works on invented data in a new temporary folder, which it keeps after a failure.
set -u
program=$(cd "$(dirname "$1")" && pwd)/$(basename "$1")
dir=$(mktemp -d "${TMPDIR:-/tmp}/closed-streams.XXXXXX") || exit 1
mkdir -p "$dir/home/.config/worklog"
# There is no folder of Claude Code, so `update` warns on stderr.
printf 'timezone = "Etc/UTC"\nstart_date = "2026-05-01"\n[sources.claude]\n[sources.zsh]\n[tracker.jira]\nproject_keys = ["PROJ"]\n' \
    > "$dir/home/.config/worklog/config.toml"
printf ': 1777885800:0;ls\n: 1777889400:0;make\n' > "$dir/home/.zsh_history"

run() { env -i HOME="$dir/home" PATH=/usr/bin:/bin "$program" --db "$@"; }
content() { sqlite3 "$1" 'PRAGMA integrity_check; PRAGMA user_version; SELECT * FROM events; SELECT * FROM decisions; SELECT * FROM labels' 2>&1; }

if ! { run "$dir/base.db" update && run "$dir/base.db" report; } > "$dir/out" 2>&1; then
    echo "can't make the example database; see $dir/out"
    exit 1
fi
expected=$(content "$dir/base.db")
case $expected in ok*make*) ;; *) echo "the example database in $dir is wrong: $expected"; exit 1 ;; esac

failures=0
n=0
for command in report 'report --csv' update resolve; do
    for closed in 0 1 2 12 012; do
        n=$((n + 1))
        db=$dir/$n.db
        cp "$dir/base.db" "$db"
        # The unquoted $command is split into words.
        case $closed in
            0) run "$db" $command <&- > "$dir/out" 2>&1 ;;
            1) run "$db" $command < /dev/null >&- 2> "$dir/out" ;;
            2) run "$db" $command < /dev/null > "$dir/out" 2>&- ;;
            12) run "$db" $command < /dev/null >&- 2>&- ;;
            012) run "$db" $command <&- >&- 2>&- ;;
        esac
        status=$?
        verdict=ok
        if [ "$(content "$db")" != "$expected" ] || [ $status -ne 0 ]; then
            verdict=FAIL
            failures=$((failures + 1))
        fi
        echo "$verdict: $command, closed: $closed, exit status $status"
    done
done
echo "$failures of $n failed"
if [ "$failures" -ne 0 ]; then
    echo "the files are in $dir"
    exit 1
fi
# Names what it made, so that it can't remove anything else.
rm -f "$dir"/*.db "$dir"/*.db-wal "$dir"/*.db-shm "$dir/out" "$dir/home/.zsh_history" \
    "$dir/home/.config/worklog/config.toml"
rmdir "$dir/home/.config/worklog" "$dir/home/.config" "$dir/home" "$dir"
