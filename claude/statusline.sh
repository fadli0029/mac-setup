#!/bin/bash
# Claude Code status line — mirrors the user's starship zsh prompt, then appends
# Claude-native session state. Receives session JSON on stdin.
#
# Left  (prompt-style):  @user  repo/subdir  [branch +~? ↑1]  py v3.12.12
# Right (claude-native): Opus 4.8  ▓▓▓░░░░░░░ 28% (143.3k)  2m31s
#
# Colors are 24-bit truecolor sampled from the kitty "frosted-silver" theme
# (~/.config/kitty/themes/frosted-silver.conf) so the header matches the terminal.

input=$(cat)

# ------------------------------------------------------------------------------
# Pastel palette (frosted-silver) — 24-bit ANSI
# ------------------------------------------------------------------------------
ESC=$'\033'
R="${ESC}[0m"
BOLD="${ESC}[1m"
fg() { printf '%s[38;2;%s;%s;%sm' "$ESC" "$1" "$2" "$3"; }

C_USER=$(fg 128 128 128)   # #808080 dim grey   (@user)
C_DIR=$(fg 208 208 208)    # #D0D0D0 fg         (directory)
C_BRANCH=$(fg 160 200 200) # #A0C8C8 cyan       ([branch])
C_GITST=$(fg 200 200 160)  # #C8C8A0 yellow     (git status symbols)
C_PY=$(fg 176 176 128)     # #B0B080 dim yellow (py version)
C_MODEL=$(fg 160 160 200)  # #A0A0C8 blue       (model)
C_TITLE=$(fg 200 184 154)  # #C8B89A warm sand   (session title, row 2)
C_DIM=$(fg 96 96 96)       # #606060 dim        (separators, duration, empty bar)
C_GREEN=$(fg 160 200 160)  # #A0C8A0
C_YELLOW=$(fg 200 200 160) # #C8C8A0
C_RED=$(fg 200 160 160)    # #C8A0A0

# ------------------------------------------------------------------------------
# Parse session JSON (single jq pass)
# ------------------------------------------------------------------------------
if command -v jq >/dev/null 2>&1; then
  IFS=$'\t' read -r MODEL CWD PCT TOKENS TRANSCRIPT < <(
    echo "$input" | jq -r '[
      (.model.display_name // "Claude"),
      (.workspace.current_dir // .cwd // "."),
      ((.context_window.used_percentage // 0) | floor),
      ((.context_window.total_input_tokens // 0) | floor),
      (.transcript_path // "")
    ] | @tsv'
  )
else
  MODEL="Claude"; CWD="$PWD"; PCT=0; TOKENS=0; TRANSCRIPT=""
fi
MODEL="${MODEL%% (*}"              # "Opus 4.8 (1M context)" -> "Opus 4.8"
case "$CWD" in ""|null|.) CWD="$PWD" ;; esac

# ------------------------------------------------------------------------------
# Directory — repo-relative like starship's truncate_to_repo, else ~-relative
# ------------------------------------------------------------------------------
REPO_ROOT=$(git -C "$CWD" rev-parse --show-toplevel 2>/dev/null)
if [ -n "$REPO_ROOT" ]; then
  REL="${CWD#"$REPO_ROOT"}"
  DIR_DISPLAY="$(basename "$REPO_ROOT")${REL}"
else
  # macOS /bin/bash is 3.2, where ${CWD/#$HOME/\~} keeps the backslash
  case "$CWD" in
    "$HOME"|"$HOME"/*) DIR_DISPLAY="~${CWD#"$HOME"}" ;;
    *)                 DIR_DISPLAY="$CWD" ;;
  esac
fi

# ------------------------------------------------------------------------------
# Git — branch + status symbols (one porcelain call)
# ------------------------------------------------------------------------------
GIT_SEG=""
if [ -n "$REPO_ROOT" ]; then
  SB=$(git -C "$CWD" status --porcelain=v1 -b 2>/dev/null)
  HEADER=$(printf '%s\n' "$SB" | head -1)
  if printf '%s' "$HEADER" | grep -q 'no branch'; then
    BRANCH=$(git -C "$CWD" rev-parse --short HEAD 2>/dev/null)
  else
    BRANCH=$(printf '%s' "$HEADER" | sed -E 's/^## //; s/\.\.\..*//; s/ .*//')
  fi
  AHEAD=$(printf '%s' "$HEADER" | grep -oE 'ahead [0-9]+' | grep -oE '[0-9]+')
  BEHIND=$(printf '%s' "$HEADER" | grep -oE 'behind [0-9]+' | grep -oE '[0-9]+')

  BODY=$(printf '%s\n' "$SB" | tail -n +2)
  SYM=""
  if [ -n "$BODY" ]; then
    printf '%s\n' "$BODY" | grep -qE '^[MADRC]' && SYM+="+"   # staged
    printf '%s\n' "$BODY" | grep -qE '^.[MD]'   && SYM+="~"   # modified
    printf '%s\n' "$BODY" | grep -qE '^\?\?'    && SYM+="?"   # untracked
  fi
  AB=""
  [ -n "$AHEAD" ]  && AB+="↑${AHEAD}"
  [ -n "$BEHIND" ] && AB+="↓${BEHIND}"

  STATUS=""
  [ -n "$SYM" ] && STATUS+=" ${C_GITST}${SYM}${R}"
  [ -n "$AB" ]  && STATUS+=" ${C_GITST}${AB}${R}"
  GIT_SEG="${C_DIM}[${R}${C_BRANCH}${BRANCH}${R}${STATUS}${C_DIM}]${R}"
fi

# ------------------------------------------------------------------------------
# Python version — only when the dir looks like a python project (starship-like)
# ------------------------------------------------------------------------------
PY_SEG=""
PYVER=""
PY_HIT=""
for d in "$CWD" "$REPO_ROOT"; do
  [ -z "$d" ] && continue
  for m in pyproject.toml setup.py setup.cfg requirements.txt Pipfile .python-version; do
    if [ -e "$d/$m" ]; then PY_HIT="$d"; break 2; fi
  done
done
{ [ -z "$PY_HIT" ] && ls "$CWD"/*.py >/dev/null 2>&1; } && PY_HIT="$CWD"
if [ -n "$PY_HIT" ]; then
  # Prefer the project interpreter (full patch, like starship's running version)
  # over the .python-version pin (often just "3.12") or the unrelated system python3.
  for vpy in "$CWD/.venv/bin/python" "$REPO_ROOT/.venv/bin/python" "$VIRTUAL_ENV/bin/python"; do
    if [ -x "$vpy" ]; then PYVER=$("$vpy" -V 2>&1 | awk '{print $2}'); break; fi
  done
  if [ -z "$PYVER" ] && [ -f "$PY_HIT/.python-version" ]; then
    PYVER=$(head -1 "$PY_HIT/.python-version" | tr -dc '0-9.')
  fi
  [ -z "$PYVER" ] && PYVER=$(python3 -V 2>&1 | awk '{print $2}')
  [ -n "$PYVER" ] && PY_SEG="${C_PY}py v${PYVER}${R}"
fi

# ------------------------------------------------------------------------------
# Context bar — fill color signals pressure (green/yellow/red)
# ------------------------------------------------------------------------------
if [ "$TOKENS" -ge 1000 ]; then
  TOK_FMT=$(awk "BEGIN { printf \"%.1fk\", $TOKENS/1000 }")
else
  TOK_FMT="$TOKENS"
fi
BAR_WIDTH=10
FILLED=$((PCT * BAR_WIDTH / 100))
[ "$FILLED" -gt "$BAR_WIDTH" ] && FILLED=$BAR_WIDTH
EMPTY=$((BAR_WIDTH - FILLED))
if   [ "$PCT" -ge 85 ]; then C_BAR=$C_RED
elif [ "$PCT" -ge 60 ]; then C_BAR=$C_YELLOW
else                         C_BAR=$C_GREEN
fi
FILL=""; PAD=""
[ "$FILLED" -gt 0 ] && printf -v FILL "%${FILLED}s" && FILL="${FILL// /▓}"
[ "$EMPTY"  -gt 0 ] && printf -v PAD  "%${EMPTY}s"  && PAD="${PAD// /░}"
BAR="${C_BAR}${FILL}${R}${C_DIM}${PAD}${R}"

# ------------------------------------------------------------------------------
# Session title — the latest "ai-title" entry Claude wrote to the transcript.
# Read from the END of the file (tac) so we grab the most recent title cheaply.
# ------------------------------------------------------------------------------
TITLE=""
if [ -n "$TRANSCRIPT" ] && [ -f "$TRANSCRIPT" ] && command -v jq >/dev/null 2>&1; then
  if command -v tac >/dev/null 2>&1; then
    LINE=$(tac "$TRANSCRIPT" 2>/dev/null | grep -m1 '"type":"ai-title"')
  else
    LINE=$(grep '"type":"ai-title"' "$TRANSCRIPT" 2>/dev/null | tail -1)
  fi
  TITLE=$(printf '%s' "$LINE" | jq -r '.aiTitle // ""' 2>/dev/null)
  [ "${#TITLE}" -gt 70 ] && TITLE="${TITLE:0:69}…"
fi

# ------------------------------------------------------------------------------
# Assemble — left (prompt-style) │ right (claude-native)
# ------------------------------------------------------------------------------
USERNAME="${USER:-$(id -un 2>/dev/null)}"
LEFT="${C_USER}@${USERNAME}${R}  ${BOLD}${C_DIR}${DIR_DISPLAY}${R}"
[ -n "$GIT_SEG" ] && LEFT+="  ${GIT_SEG}"
[ -n "$PY_SEG" ]  && LEFT+="  ${PY_SEG}"

RIGHT="${C_MODEL}${MODEL}${R}  ${BAR} ${PCT}% ${C_DIM}(${TOK_FMT})${R}"

printf '%s  %s│%s  %s\n' "$LEFT" "$C_DIM" "$R" "$RIGHT"
[ -n "$TITLE" ] && printf '%s↳%s %s%s%s\n' "$C_DIM" "$R" "$C_TITLE" "$TITLE" "$R"

# Claude Code blanks the status line on a non-zero exit, and the title line above
# is a short-circuit that fails whenever there is no title.
exit 0
