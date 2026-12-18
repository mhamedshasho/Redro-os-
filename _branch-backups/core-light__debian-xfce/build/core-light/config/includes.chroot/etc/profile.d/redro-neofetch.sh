if [ -n "${BASH_VERSION:-}" ] && [ -t 1 ] && command -v neofetch >/dev/null 2>&1; then
  neofetch --ascii /usr/local/share/redro/neofetch-logo.txt
fi
