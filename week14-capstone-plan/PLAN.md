# Capstone Plan: Disk Space Watchdog

## Problem
While developing my Black & White application, I ran out of disk space which caused builds to fail & interrupted my development process. I had to spend time clearing caches & moving files to an external drive. An automated disk space watchdog would help me detect low storage before it becomes a problem preventing build failures & reducing development downtime.

## What it does
Script: disk-watchdog.sh
Default warning threshold: 80%

Options:
- --help
- --threshold NUMBER
- --test NUMBER

Example run:
./disk-watchdog.sh --test 92

Expected output:
Disk usage: 92%
WARNING: High disk usage

Exit codes:
- 0: Normal disk usage
- 1: Invalid input
- 2: Unable to read disk usage or write log
- 3: High disk usage

## How it works
Estimated size: 60 to 80 lines.

Functions:
- usage(): Display help.
- log(): Record timestamped messages.
- get_usage(): Retrieve disk usage.
- validate_input(): Check user input.
- check_usage(): Compare usage against the threshold.

Commands: df, tail, tr, and date.

My terminal test returned 71% actual disk usage using the df, tail, & tr commands. My spike used a simulated disk usage of 92% & successfully displayed a warning bc it exceeded the 80% threshold. This confirmed that I could extract disk usage as a number & use a conditional statement to detect high storage usage.

## What can go wrong
- Invalid threshold: print "Invalid threshold" and exit 1.
- Disk usage unavailable: print "Cannot read disk usage" and exit 2.
- Log failure: print "Cannot write log" and exit 2.

Log file: watchdog.log

Example log entry:
2026-12-12 06:00:00 WARNING: Disk usage 92%

## How I will test it
- Simulated 45% usage: normal, exit 0.
- Simulated 92% usage: warning, exit 3.
- Invalid input: error, exit 1.
- Exactly 80% usage: warning, exit 3.

Using simulated data allows me to test different disk usage percentages w/out actually filling up my storage. This lets me safely verify normal conditions, warning thresholds, & error handling without risking data loss or interrupting my development environment.

## Week 15 schedule
- Day 1: Build core functions - 2 hours.
- Day 2: Add validation and logging - 2 hours.
- Day 3: Test and troubleshoot - 2 hours.
- Day 4: README and final testing - 1 hour.
- Day 5: Screencast and submission - 1 hour.

Total: 8 hours.

I will make my first Git commit after completing the core functions & my second commit after adding error handling, logging, & testing. On the final day, I will record a 60–90 second screencast demonstrating the script & its results. If I run short on time, I will eliminate optional features such as color-coded output & customizable log locations while keeping the core functionality intact.

# Capstone Plan
## Problem
## What it does
## How it works
## What can go wrong
## How I will test it
## Week 15 schedule
