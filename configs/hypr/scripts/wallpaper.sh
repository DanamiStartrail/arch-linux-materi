#!/usr/bin/env bash
# Pemilih wallpaper dan animasi untuk awww.
# Pakai: wallpaper.sh {pick|transition|login-transition|random|init}
DIR="$HOME/Pictures/Wallpapers"
CONF="$HOME/.config/hypr/wallpaper.conf"
THEME="$HOME/.config/rofi/wallpaper.rasi"
TRANSITIONS="simple fade left right top bottom wipe wave grow center any outer random none"

[ -f "$CONF" ] && . "$CONF"
WALLPAPER="${WALLPAPER:-}"
TRANSITION="${TRANSITION:-fade}"
LOGIN_TRANSITION="${LOGIN_TRANSITION:-grow}"
DURATION="${DURATION:-1.2}"

save() {
cat > "$CONF" << CFG
WALLPAPER="$WALLPAPER"
TRANSITION="$TRANSITION"
LOGIN_TRANSITION="$LOGIN_TRANSITION"
DURATION="$DURATION"
CFG
}

start_daemon() {
  pgrep -x awww-daemon > /dev/null || setsid awww-daemon > /dev/null 2>&1 &
  for _ in $(seq 1 50); do
    awww query > /dev/null 2>&1 && return 0
    sleep 0.1
  done
  return 1
}

apply() {
  local file="$1" type="$2"
  [ -f "$file" ] || { notify-send "Wallpaper" "File tidak ditemukan: $file"; return 1; }
  awww img "$file" --transition-type "$type" --transition-duration "$DURATION" --transition-fps 60
}

list() {
  shopt -s nullglob nocaseglob
  local f
  for f in "$DIR"/*.{jpg,jpeg,png,webp,gif}; do
    echo -en "$(basename "$f")\0icon\x1f$f\n"
  done
}

pick() {
  local sel
  sel=$(list | rofi -dmenu -i -show-icons -p "Wallpaper" -theme "$THEME") || exit 0
  [ -n "$sel" ] || exit 0
  WALLPAPER="$DIR/$sel"
  start_daemon && apply "$WALLPAPER" "$TRANSITION" && save
}

choose() {
  local var="$1" sel
  sel=$(printf '%s\n' $TRANSITIONS | rofi -dmenu -i -p "Animasi") || exit 0
  [ -n "$sel" ] || exit 0
  printf -v "$var" '%s' "$sel"
  save
  start_daemon || exit 1
  if [ -f "$WALLPAPER" ]; then
    awww clear 1e1e2e
    sleep 0.3
    apply "$WALLPAPER" "$sel"
  fi
}

random() {
  shopt -s nullglob nocaseglob
  local files=("$DIR"/*.{jpg,jpeg,png,webp,gif})
  [ ${#files[@]} -gt 0 ] || exit 1
  WALLPAPER="${files[RANDOM % ${#files[@]}]}"
  start_daemon && apply "$WALLPAPER" "$TRANSITION" && save
}

init() {
  start_daemon || exit 1
  if [ -f "$WALLPAPER" ]; then
    awww clear 1e1e2e
    sleep 0.4
    apply "$WALLPAPER" "$LOGIN_TRANSITION"
  fi
}

case "$1" in
  pick) pick ;;
  transition) choose TRANSITION ;;
  login-transition) choose LOGIN_TRANSITION ;;
  random) random ;;
  init) init ;;
  *) echo "Pakai: $0 {pick|transition|login-transition|random|init}" ;;
esac
