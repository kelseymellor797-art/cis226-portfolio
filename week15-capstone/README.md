
# Disk Space Watchdog

## What It Does

Disk Space Watchdog is a Bash utility that checks how much disk space is being used & warns the user when the disk usage reaches or exceeds a specified threshold.

I decided to create this tool bc running out of disk space while working on development projects has been an issue for me. Having a tool that warns me before I completely run out of storage can help prevent unnecessary interruptions while I'm working.

The default threshold is 80%. The live check measures the filesystem containing the current working directory. I also included a test mode so the user can test different disk usage percentages w/out actually having to fill up their disk. The script also keeps a log of its activity.

## Requirements

- Bash
- Linux or a compatible Bash environment
- df
- tail
- tr
- date
- Write permissions in the working directory

## How to Run

Open the terminal & navigate to the directory where disk-watchdog.sh is located.

Run the script:

```bash
bash disk-watchdog.sh
```

Display the help menu:

```bash
bash disk-watchdog.sh --help
```

Test normal disk usage:

```bash
bash disk-watchdog.sh --test 45
```

Test high disk usage:

```bash
bash disk-watchdog.sh --test 92
```

Test the script w/ a custom threshold:

```bash
bash disk-watchdog.sh --threshold 95 --test 92
```

## Options & Arguments

| Option | Description |
| --- | --- |
| -h or --help | Displays instructions on how to use the script |
| --threshold NUMBER | Allows the user to change the warning threshold |
| --test NUMBER | Allows the user to simulate disk usage |

The default threshold is 80% but the user can change it to any whole number from 1 to 100.

Test mode accepts whole numbers from 0 to 100.

### Exit Codes

| Code | Meaning |
| --- | --- |
| 0 | Normal disk usage or help menu |
| 1 | Invalid input or argument |
| 2 | Unable to read disk usage or write to the log |
| 3 | Disk usage reached or exceeded the threshold |

## Actual Normal Run Output

Command:

```bash
bash disk-watchdog.sh --test 45
```

Output:

```text
Disk usage: 45%
OK: Disk usage normal
```

Exit code: 0

The script displays an OK message bc the simulated disk usage is below the default threshold of 80%.

## Actual Error Output

### High Disk Usage

Command:

```bash
bash disk-watchdog.sh --test 92
```

Output:

```text
Disk usage: 92%
WARNING: High disk usage
```

Exit code: 3

The script displays a warning bc the simulated disk usage exceeds the default threshold.

### Invalid Input

Command:

```bash
bash disk-watchdog.sh --test 101
```

Output:

```text
Invalid test usage: use a number from 0 to 100
```

Exit code: 1

The script rejects the input bc 101 is outside of the accepted range.

## Logging & Example Log Entries

The script automatically creates a file called watchdog.log in the current working directory.

I included logging so the user can keep track of previous disk usage checks & any warnings or errors that occurred.

Each log entry includes the date & time along w/ a message explaining what happened.

New entries are added to the existing log file w/out deleting or overwriting previous entries.

Using the help option does not create a log entry.

Example log entries:

```text
2026-12-12 23:01:27 Start: threshold 80%
2026-12-12 23:01:27 OK: Disk usage 45%
2026-12-12 23:01:27 Start: threshold 80%
2026-12-12 23:01:27 WARNING: Disk usage 92%
2026-12-12 23:01:27 ERROR: Invalid test usage: use a number from 0 to 100
```

To view the log file:

```bash
cat watchdog.log
```

## Files

| File | Description |
| --- | --- |
| disk-watchdog.sh | Main Bash script |
| README.md | Project documentation & instructions |
| run-tests.sh | Script used for automated testing |
| watchdog.log | Automatically generated log file (not committed) |
| real-run.txt | Local output from an actual disk usage check (not required for submission) |

## Author

Kelsey Mellor

CIS 226 - Capstone Project

Fall 2026

Development note: AI assistance was used for the initial reference implementation, testing and code review. I revised the explanations and documentation.

## Verification & Testing

To run the automated tests:

```bash
bash run-tests.sh
```

The test runner checks the following:

- Help menu
- Normal disk usage
- High disk usage
- Threshold boundaries
- Invalid input
- Missing arguments
- Custom thresholds
- Timestamped log entries
- Simulated logging failures
- Simulated disk reading failures

The previously recorded test run passed all 13 checks.

## Design Notes

I separated the different tasks into functions bc it makes the code easier to read & understand. It also allows me to reuse sections of code w/out having to write the same code multiple times.

- usage(): Displays instructions on how to use the script.
- log(): Records messages along w/ the date & time.
- fail(): Handles errors & exits with the appropriate status code.
- validate_input(): Makes sure the input is valid & within the accepted range.
- get_usage(): Checks actual disk usage or uses the simulated test value.
- check_usage(): Compares the disk usage to the specified threshold & determines whether or not a warning needs to be displayed.
- main(): Processes the command line options and calls the functions in order.

I included test mode bc I wanted to be able to test the functionality of the script w/out having to intentionally fill up my disk or change any of its contents.
