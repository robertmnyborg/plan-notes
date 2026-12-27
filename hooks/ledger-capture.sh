#!/bin/bash
# ledger-capture.sh — SessionEnd hook. Hands the finished session's transcript to
# `plan-decisions session`, which appends the decisions the user made and the
# assumptions Claude made on its own, each with the risk it accepts and the
# signal that shows it broke, to the project's decision-ledger.md.
# Detached: never blocks or slows session exit. Log per session in
# LEDGER_CAPTURE_LOGS (default ~/.claude/ledger-capture-logs). Skips the extraction's own `claude -p` session
# (LEDGER_CAPTURE set) and sessions with under 2 human messages (scheduled runs).
# Why: 102 plans saved over six weeks produced 0 ledger entries, because only
# plan-mode exits fed the ledger and most choices are made in chat.
# Kill condition: 4 straight weekly reviews where you read no entry.
[ -n "$LEDGER_CAPTURE" ] && exit 0
INPUT=$(cat)
TRANSCRIPT=$(printf '%s' "$INPUT" | python3 -c 'import json,sys; print(json.load(sys.stdin).get("transcript_path") or "")' 2>/dev/null)
[ -f "$TRANSCRIPT" ] || exit 0
LOGDIR="${LEDGER_CAPTURE_LOGS:-$HOME/.claude/ledger-capture-logs}"
LOGDIR="${LOGDIR/#\~/$HOME}"; BIN="${PLAN_NOTES_BIN:-$HOME/bin}"; BIN="${BIN/#\~/$HOME}"   # settings.json env does not expand ~
mkdir -p "$LOGDIR"
LOG="$LOGDIR/$(date +%Y-%m-%d)-$(basename "$TRANSCRIPT" .jsonl).log"
nohup python3 "$BIN/plan-decisions" session "$TRANSCRIPT" >"$LOG" 2>&1 </dev/null &
disown
exit 0
