#!/usr/bin/env bash
set -euo pipefail

# Connect to one level of the OverTheWire Bandit wargame over SSH.
# Usage: ./bandit.sh <level>      (level is a whole number from 0 to 12)
# SSH asks for the password itself; no password is stored in this script.

readonly host="bandit.labs.overthewire.org"
readonly port=2220
readonly max_level=12

if [[ $# -ne 1 ]]; then
    echo "Usage: $0 <level>   (a number from 0 to ${max_level})" >&2
    exit 1
fi

level="$1"

if [[ ! "$level" =~ ^[0-9]+$ ]]; then
    echo "Error: level must be a number, got '${level}'" >&2
    exit 2
fi

# 10# forces base 10, so "08" is eight and not a bad octal number.
if (( 10#$level > max_level )); then
    echo "Error: level ${level} is outside the range I played (0-${max_level})" >&2
    exit 3
fi

user="bandit$((10#$level))"
echo "Connecting as ${user} to ${host}:${port} ..."
exec ssh "${user}@${host}" -p "$port"
