#!/bin/bash
# spike.sh - Can I detect high disk usage?
mkdir -p testdata
echo "92%" > testdata/usage.txt
usage=$(tr -dc '0-9' < testdata/usage.txt)
echo "Disk usage: $usage%"
if [[ $usage -ge 80 ]]; then
    echo "WARNING: High disk usage"
else
    echo "OK: Disk usage is normal"
fi
