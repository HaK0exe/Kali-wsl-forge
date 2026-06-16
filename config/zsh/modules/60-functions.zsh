mkcd() {
  mkdir -p "$1" && cd "$1"
}

pathuniq() {
  awk -v RS=: '!seen[$0]++ { values[++count]=$0 } END { for (i=1; i<=count; i++) printf "%s%s", values[i], (i<count ? ":" : ORS) }' <<<"$PATH"
}
