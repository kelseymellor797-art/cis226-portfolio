#!/bin/bash
set -u
cd "$(dirname "$0")"
passed=0; failed=0
check() {
  local expected=$1 label=$2 actual output; shift 2
  output=$(./disk-watchdog.sh "$@" 2>&1); actual=$?
  printf '%s: expected=%s actual=%s\n%s\n' "$label" "$expected" "$actual" "$output"
  if [[ $actual == "$expected" ]]; then ((passed+=1)); else ((failed+=1)); fi
}
check 0 Help --help
check 0 Normal --test 45
check 3 High --test 92
check 3 Boundary --test 80
check 1 Invalid --threshold nope
check 1 Missing --test
check 0 Zero --test 0
check 0 Custom --threshold 95 --test 92
check 1 Above-range --test 101
check 1 Unknown --bad
printf '\nTimestamped log:\n'; tail -n 8 watchdog.log
if grep -Eq '^[0-9]{4}-[0-9]{2}-[0-9]{2} [0-9]{2}:[0-9]{2}:[0-9]{2} WARNING: Disk usage 92%$' watchdog.log; then ((passed+=1)); else ((failed+=1)); fi
mv watchdog.log saved-test.log
mkdir watchdog.log
check 2 Log-failure --test 45
rmdir watchdog.log
mv saved-test.log watchdog.log
mkdir -p fake-bin
printf '#!/bin/bash\nexit 1\n' > fake-bin/df
chmod +x fake-bin/df
PATH="$PWD/fake-bin:$PATH" check 2 Disk-read-failure
printf '\nPassed: %s; Failed: %s\n' "$passed" "$failed"
(( failed == 0 ))
