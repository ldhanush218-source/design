#!/bin/bash
# ─────────────────────────────────────────────────────────────
#  My Laboratory, My Home — double-click to start.
#  Opens home.html in your browser AND starts the hand-gesture
#  camera (gesture_control.py) at the same time.
#  Stop: press Q (or Esc) in the camera window, or close this window.
# ─────────────────────────────────────────────────────────────
cd "$(dirname "$0")" || exit 1
clear
echo "🏠  My Laboratory, My Home"
echo

# Find a Python that already has the gesture libraries installed
PY=""
for c in python3 /Library/Frameworks/Python.framework/Versions/Current/bin/python3 /opt/homebrew/bin/python3 /usr/local/bin/python3 /usr/bin/python3; do
  if command -v "$c" >/dev/null 2>&1 && "$c" -c "import importlib.util as u, sys; sys.exit(any(u.find_spec(m) is None for m in ('cv2','mediapipe','websockets','PIL','numpy')))" >/dev/null 2>&1; then
    PY="$c"; break
  fi
done

if [ -z "$PY" ]; then
  echo "The hand-gesture libraries are not installed yet (needs internet once, a few minutes)."
  echo "They need Python 3.9 - 3.12 (download 3.12 from python.org if you have none or a newer one)."
  read -r -p "Install them now? [y/N] " a
  if [[ "$a" =~ ^[Yy] ]]; then
    python3 -m pip install --user -r requirements.txt && PY="python3"
  fi
fi

# Open the home page in the default browser
open "home.html"
echo "✅  Opened home.html in your browser."

if [ -n "$PY" ]; then
  echo "📷  Starting the gesture camera…"
  echo "    RIGHT hand: open = explode · fist = assemble"
  echo "    LEFT hand : fist + twist = rotate · thumb–index spread = speed"
  echo "    Press Q in the camera window to stop."
  echo
  "$PY" gesture_control.py "$@"
  echo
  echo "Gesture camera stopped. You can close this window."
else
  echo "⚠️   Gesture control is not running (libraries missing). The pages still work with the mouse."
  read -r -p "Press Enter to close."
fi
