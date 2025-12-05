#!/opt/homebrew/bin/bash

SESSION_NAME="$1"
NAIRR="$HOME/Work/xdmod-nairr"
CCR="$HOME/Work/ccr-private-xdmod"
REPORTS="$HOME/Work/nairr_reports"
XSEDE="$HOME/Work/xdmod-xsede"
XDMOD="$HOME/xdmod"

send_ctrl_n() {
	tmux send-keys -t "$1" C-n
}

nairr_setup() {
	echo "Creating new session '$SESSION_NAME'..."

	tmux new-session -d -s "$SESSION_NAME" -c "$NAIRR" -n "xdmod-nairr"
	sleep 1

	tmux new-window -t "${SESSION_NAME}:" -c "$NAIRR" -n "nairr_dev_ssh"
	tmux new-window -t "${SESSION_NAME}:" -c "$CCR" -n "ccr-private-xdmod"
	tmux new-window -t "${SESSION_NAME}:" -c "$REPORTS" -n "nairr-reports"
	sleep 1

	tmux attach -t "$SESSION_NAME"
}

nairr_with_xsede() {
	echo "Creating new session '$SESSION_NAME'..."

	# First tab: NAIRR
	tmux new-session -d -s "$SESSION_NAME" -c "$NAIRR"
	tmux rename-window -t "$SESSION_NAME:0" "xdmod-nairr"
	sleep 1
	send_ctrl_n "$SESSION_NAME:0.0"

	# Second tab: XSEDE
	tmux new-window -t "$SESSION_NAME" -c "$XSEDE"
	tmux rename-window -t "$SESSION_NAME:1" "xsede"
	sleep 1
	send_ctrl_n "$SESSION_NAME:1.0"

	# Third Tab: XDMOD
	tmux new-window -t "$SESSION_NAME" -c "$XDMOD"
	tmux rename-window -t "$SESSION_NAME:2" "xdmod"
	sleep 1
	send_ctrl_n "$SESSION_NAME:2.0"

	# Attach
	tmux attach -t "$SESSION_NAME"
}

generic_session() {
	echo "Creating generic session '$SESSION_NAME'..."
	tmux new-session -d -s "$SESSION_NAME"
	tmux rename-window -t "$SESSION_NAME:0" "main"
	tmux send-keys -t "$SESSION_NAME:0.0" "clear" C-m
	tmux attach -t "$SESSION_NAME"
}

if [[ -z "$SESSION_NAME" ]]; then
	echo "Usage: $0 <session_name>"
	exit 1
fi

if tmux has-session -t "$SESSION_NAME" 2>/dev/null; then
	echo "Session '$SESSION_NAME' already exists. Attaching..."
	tmux attach -t "$SESSION_NAME"
else
	if [[ "$SESSION_NAME" == "nairr_dev" ]]; then
		nairr_setup
	else
		generic_session
	fi
fi
