#!/usr/bin/env bash
# Drive a private pseudo-terminal and inspect the cells a reader would see.
set -euo pipefail
cd "$(dirname "$0")/.."
helper=mockup/node_modules/@black-belt-badger/tui-mockup-kit/test/tmux.sh
if [[ ! -f $helper ]]; then echo 'Run bash mockup/setup.sh first.' >&2; exit 1; fi
source "$helper"
terminal_test_init

check_suspend() {
  start_terminal suspend-paused 132 20 --job-control "$@"
  terminal_wait_for 'Tried 0/3'
  send_keys Tab Enter
  terminal_wait_for 'LOCAL ONLY' 'Choose an ending'
  send_keys Enter
  terminal_wait_for 'Hello!' 'Tried 1/3'
  send_keys Enter Enter
  terminal_wait_for 'LOCAL ONLY' 'Choose an ending' 'Hel' 'Tried 1/3'
  for trigger in key signal; do
    terminal_suspend "$trigger"
    if [[ $trigger == key ]]; then resize_preview 40 12; else resize_preview 132 20; fi
    terminal_foreground
    terminal_wait_for 'LOCAL ONLY' 'Choose an ending' 'Hel' 'Tried 1/3'
    terminal_check_takeover
  done
  paste_text x
  send_keys Escape
  terminal_wait_for 'Stopped by you' 'Tried 2/3'
  send_keys q
  terminal_wait_for_exit 0
  echo 'PASS paused local replay, partial reply and endings checklist survive both stops'
}

if [[ ${1:-} == --suspend-runner ]]; then
  shift
  check_suspend "$@"
  exit 0
fi
bash "$(dirname "$helper")/player-startup.sh"
bash "$(dirname "$helper")/player-runtime.sh"
check_suspend ./play "$@"

# Normal replay screens must identify themselves as offline in the same frame.
wait_for_text() {
  case "$1" in
    'Resize to 40x12') terminal_wait_for "$1" ;;
    *) terminal_wait_for "$1" 'OFFLINE REPLAY' ;;
  esac
}
play_cloud() {
  send_keys Enter
  wait_for_text 'Review cloud replay'
  wait_for_text '$0.002300'
  send_keys Enter
  wait_for_text 'Choose an ending'
  wait_for_text 'Hel'
}

start_player replay 40 11 "$@"
terminal_wait_for 'Resize to 40x12' 'Ctrl+C exits'
terminal_check_takeover
resize_preview 132 20
terminal_wait_for 'OFFLINE REPLAY' 'CLOUD via daemon' 'Greet me in one word.' 'No request yet.' 'Tried 0/3'
if [[ " $* " == *' --mono '* || -n ${NO_COLOR:-} ]]; then
  frame=$(capture_frame -e)
  if [[ "$frame" == *$'\033['* ]]; then echo 'Styled cells in monochrome mode' >&2; exit 1; fi
fi
send_keys Enter
wait_for_text '$0.002300'
send_keys Escape
wait_for_text 'Draft'
send_keys Tab
wait_for_text 'LOCAL ONLY'
send_keys Tab
wait_for_text 'CLOUD direct'
send_keys Tab
wait_for_text 'CLOUD via daemon'

play_cloud
# Only the real Enter below may finish this attempt.
paste_text $'xq\t\r\003'
send_keys Enter
wait_for_text 'Hello!'
wait_for_text '$0.001460'
wait_for_text '50 tokens per second'
wait_for_text '$0.001200'
wait_for_text '$0.000200'
wait_for_text '$0.000060'
wait_for_text '- Connection lost'
send_keys Enter
wait_for_text 'Draft'

play_cloud
resize_preview 40 12
terminal_wait_for 'Choose an ending' 'Hel' 'CLOUD via daemon' 'Tried 1/3' 'No network'
terminal_resize_roundtrip 40 12 'qx' x Enter
terminal_wait_for 'Choose an ending' 'Hel' 'CLOUD via daemon' 'Tried 1/3'
send_keys Escape
terminal_wait_for 'Stopped by you' 'Tried 2/3'
resize_preview 30 8
wait_for_text 'Resize to 40x12'
resize_preview 80 16
wait_for_text 'Stopped by you'
send_keys Enter
wait_for_text 'Draft'

play_cloud
send_keys x
terminal_wait_for 'OFFLINE REPLAY' 'Incomplete' 'Hel' 'HTTP 200, then EOF. Usage unknown.' 'Tried 3/3'
send_keys Enter
terminal_wait_for 'OFFLINE REPLAY' 'Draft' 'Tried 3/3' 'No request yet.'
send_keys Tab
wait_for_text 'LOCAL ONLY'
send_keys Enter
wait_for_text 'Choose an ending'
send_keys q
terminal_wait_for_exit 0

start_player paused 132 20 "$@"
wait_for_text 'CLOUD via daemon'
play_cloud
send_keys C-c
terminal_wait_for_exit 130

terminal_check_small_interrupt 40 12 "$@"
echo 'PASS all endings, route changes, paste, resize, quit, Ctrl+C and tty restoration'
