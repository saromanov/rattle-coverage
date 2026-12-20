#!/usr/bin/env bash
set -euo pipefail
if [[ $# != 3 || -z $1 || -z $2 || -z $3 || $3 == /* ]]; then
  echo 'usage: import.sh OWNER/REPO REVISION RELATIVE_SCAN_ROOT < census.json' >&2
  exit 2
fi
jq -e --arg repository "$1" --arg revision "$2" --arg root "$3" \
  --arg producer_revision ce7b5e8764d7d996d4fadbdfa56fa362b44c96b6 \
  -f "$(dirname "$0")/import-census.jq"
