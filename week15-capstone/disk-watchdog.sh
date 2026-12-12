#!/bin/bash
# tells the system to use Bash to run this script
# -e exits on unhandled command failures.
# -u treats unset variables as errors.
# pipefail reports failures in pipelines.
set -euo pipefail
# sets the name of the file where activity will be recorded
LOG_FILE="watchdog.log"
# sets the default disk usage warning threshold to 80%
threshold=80
# creates an empty variable for simulated disk usage
test_usage=""

# displays instructions on how to use the script
usage() {
  printf '%s\n' 'Usage: ./disk-watchdog.sh [--threshold NUMBER] [--test NUMBER]' \
    '       ./disk-watchdog.sh --help' \
    'Warn when disk usage reaches the threshold (default 80%).'
}

# records msgs in the log file
log() {
  # adds the current date, time, & msg to the log file
  # $* represents all arguments passed into this function
  # >> appends information w/out overwriting existing entries
  # 2>/dev/null hides error output from printf
  if ! printf '%s %s\n' "$(date '+%Y-%m-%d %H:%M:%S')" "$*" 2>/dev/null >> "$LOG_FILE"; then
    # displays an error if the log file cannot be written to
    # >&2 sends the msg to stderr
    printf '%s\n' 'Cannot write log: check permissions and make sure watchdog.log is a file.' >&2
    # exits the script with an operational error status
    exit 2
  fi
}

# handles errors by displaying & logging an error msg
fail() {
  # displays the second argument as an error msg
  printf '%s\n' "$2" >&2
  # records the error msg in the log file
  log "ERROR: $2"
  # exits using the status code provided as the first argument
  exit "$1"
}

# checks whether a number entered by the user is valid
validate_input() {
  # creates local variables for the entered value, minimum allowed value & error msg
  local value=$1 min=$2 message=$3
  # uses a regular expression to check that the input contains only one to three numerical digits
  # if the input is invalid it calls the fail function
  [[ $value =~ ^[0-9]{1,3}$ ]] || fail 1 "$message"
  # checks that the value is between the min & 100
  # 10# forces Bash to interpret the number as base 10
  (( 10#$value >= min && 10#$value <= 100 )) || fail 1 "$message"
}

# retrieves the current disk usage %
get_usage() {
  # creates local variables for storing disk info
  local line filesystem blocks used available percent mount
  # if a test value was provided it uses that value instead of checking actual disk usage & exits the function
  if [[ -n $test_usage ]]; then disk_usage=$((10#$test_usage)); return; fi
  # uses df to retrieve disk usage for the current dir
  # -P provides a standardized output format
  # tail -n 1 selects the last line of the output
  # if the command fails it calls the fail function
  line=$(df -P . | tail -n 1) || fail 2 'Cannot read disk usage: check the current directory and run df -P . to troubleshoot.'
  # separates the disk info into individual variables
  # -r prevents backslashes from being treated as escape characters
  # <<< passes the contents of line into the read command
  read -r filesystem blocks used available percent mount <<< "$line"
  # removes the % symbol from the disk usage value so it can be used in numerical comparisons
  percent=$(printf '%s' "$percent" | tr -d '%')
  # checks that the disk usage contains only numerical digits
  [[ $percent =~ ^[0-9]{1,3}$ ]] || fail 2 'Cannot read disk usage: check the current directory and run df -P . to troubleshoot.'
  # checks that the disk usage does not exceed 100%
  (( 10#$percent <= 100 )) || fail 2 'Cannot read disk usage: check the current directory and run df -P . to troubleshoot.'
  # converts the % into a base 10 integer and stores it in the disk_usage variable
  disk_usage=$((10#$percent))
}

# compares the disk usage against the warning threshold
check_usage() {
  # displays the current disk usage %
  # %% prints a literal % symbol
  printf 'Disk usage: %s%%\n' "$disk_usage"
  # checks whether disk usage is equal to or greater than the configured warning threshold
  if (( disk_usage >= threshold )); then
    # displays a warning msg to the user
    printf '%s\n' 'WARNING: High disk usage'
    # records the warning & disk usage in the log file
    log "WARNING: Disk usage $disk_usage%"
    # exits with status code 3 to indicate high disk usage
    exit 3
  fi
  # displays a normal status msg if disk usage is below the warning threshold
  printf '%s\n' 'OK: Disk usage normal'
  # records the successful disk usage check in the log file
  log "OK: Disk usage $disk_usage%"
}

# Handles command line arguments and runs the disk usage check.
main() {
  # loops through all command line arguments
  # $# represents the number of remaining arguments
  while (( $# > 0 )); do
    # checks the first argument to determine which option the user selected
    case $1 in
      # displays the help instructions & exits successfully
      -h|--help) usage; exit 0 ;;
      # allows the user to change the warning threshold
      --threshold)
        # checks that a value was provided after --threshold
        (( $# >= 2 )) || fail 1 'Invalid threshold: provide a number from 1 to 100'
        # validates that the entered threshold is between 1 & 100
        validate_input "$2" 1 'Invalid threshold: use a number from 1 to 100'
        # updates the threshold & removes the two processed arguments so the loop can continue
        threshold=$((10#$2)); shift 2 ;;
      # allows the user to simulate disk usage for testing
      --test)
        # checks that a value was provided after --test
        (( $# >= 2 )) || fail 1 'Invalid test usage: provide a number from 0 to 100'
        # validates that the test value is between 0 & 100
        validate_input "$2" 0 'Invalid test usage: use a number from 0 to 100'
        # stores the simulated disk usage & removes the two processed arguments.
        test_usage=$2; shift 2 ;;
      # handles any unrecognized command line options
      *) fail 1 'Unknown option: use --help' ;;
    esac
  done
  # records the start of the script & the current threshold
  log "Start: threshold $threshold%"
  # calls the function that retrieves actual or simulated disk usage
  get_usage
  # calls the function that checks disk usage & reports the result
  check_usage
}

main "$@"
