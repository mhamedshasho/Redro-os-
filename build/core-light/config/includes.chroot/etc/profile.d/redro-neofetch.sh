if [ -n "${BASH_VERSION:-}" ] && [ -t 1 ] && command -v fastfetch >/dev/null 2>&1; then
  fastfetch --logo-type file --logo /usr/local/share/redro/neofetch-logo.txt
fi
