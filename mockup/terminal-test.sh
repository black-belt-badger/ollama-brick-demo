#!/usr/bin/env bash
# Drive a private pseudo-terminal and inspect the cells a reader would see.
set -euo pipefail
cd "$(dirname "$0")/.."
tmp=$(mktemp -d)
preview_tmux() { tmux -S "$tmp/session" -f /dev/null "$@"; }
cleanup_preview() {
  preview_tmux kill-server 2>/dev/null || true
  rm -f "$tmp"/{before,after,session}
  rmdir "$tmp"
}
trap cleanup_preview EXIT

start_player() {
  session=$1
  shift
  preview_tmux new-session -d -s "$session" -x 132 -y 20 \
    -e "TEST_TMP=$tmp" -e "PLAYER_FLAGS=$*" \
    'stty -g > "$TEST_TMP/before"; ./play $PLAYER_FLAGS; result=$?; stty -g > "$TEST_TMP/after"; echo "status=$result"; sleep 60'
}
send_keys() { preview_tmux send-keys -t "$session" "$@"; }
resize_preview() { preview_tmux resize-window -t "$session" -x "$1" -y "$2"; }
wait_for_text() {
  local frame attempt
  for ((attempt=0;attempt<100;attempt++)); do
    frame=$(preview_tmux capture-pane -pt "$session")
    if [[ "$frame" == *"$1"* ]]; then
      case "$1" in
        status=*|'Resize to 40x12') return ;;
        *) [[ "$frame" == *'OFFLINE REPLAY'* ]] && return ;;
      esac
    fi
    sleep .05
  done
  printf 'Missing %s in\n%s\n' "$1" "$frame" >&2
  exit 1
}
play_cloud() {
  send_keys Enter
  wait_for_text 'Review cloud replay'
  wait_for_text '$0.002300'
  send_keys Enter
  wait_for_text 'Choose an ending'
  wait_for_text 'Hel'
}

start_player replay "$@"
wait_for_text 'Greet me in one word.'
wait_for_text 'CLOUD via daemon'
if [[ " $* " == *' --mono '* || -n ${NO_COLOR:-} ]]; then
  frame=$(preview_tmux capture-pane -ept "$session")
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
# If bracketed paste leaks through as keystrokes, q will terminate the player.
preview_tmux set-buffer 'q'
preview_tmux paste-buffer -p -t "$session"
send_keys Enter
wait_for_text 'Hello!'
wait_for_text '$0.001460'
send_keys Enter
wait_for_text 'Draft'

play_cloud
resize_preview 40 12
send_keys Escape
wait_for_text 'Stopped by you'
resize_preview 30 8
wait_for_text 'Resize to 40x12'
resize_preview 80 16
wait_for_text 'Stopped by you'
send_keys Enter
wait_for_text 'Draft'

play_cloud
send_keys x
wait_for_text 'Incomplete'
wait_for_text 'HTTP 200'
send_keys Enter
wait_for_text 'Draft'
send_keys Tab
wait_for_text 'LOCAL ONLY'
send_keys Enter
wait_for_text 'Choose an ending'
send_keys q
wait_for_text 'status=0'
cmp "$tmp/before" "$tmp/after"

start_player interrupt "$@"
wait_for_text 'CLOUD via daemon'
resize_preview 30 8
wait_for_text 'Resize to 40x12'
send_keys C-c
wait_for_text 'status=130'
cmp "$tmp/before" "$tmp/after"
echo 'PASS all endings, route changes, paste, resize, quit, Ctrl+C and tty restoration'
